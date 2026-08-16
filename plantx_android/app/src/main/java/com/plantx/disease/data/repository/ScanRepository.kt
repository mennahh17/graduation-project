package com.plantx.disease.data.repository

import android.graphics.Bitmap
import android.net.Uri
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Query
import com.google.firebase.storage.FirebaseStorage
import com.plantx.disease.domain.model.ScanRecord
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.tasks.await
import java.io.ByteArrayOutputStream
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class ScanRepository @Inject constructor(
    private val auth: FirebaseAuth,
    private val firestore: FirebaseFirestore,
    private val storage: FirebaseStorage,
) {
    private val scansCollection get() = firestore.collection("scans")

    suspend fun saveScan(
        record: ScanRecord,
        bitmap: Bitmap?,
    ): Result<String> = runCatching {
        val uid = auth.currentUser?.uid ?: error("Not authenticated")
        val scanId = UUID.randomUUID().toString()

        var imageUrl = record.imageUrl
        if (bitmap != null && imageUrl.isBlank()) {
            imageUrl = uploadImage(uid, scanId, bitmap)
        }

        val toSave = record.copy(
            id = scanId,
            userId = uid,
            imageUrl = imageUrl,
            timestamp = System.currentTimeMillis(),
        )
        scansCollection.document(scanId).set(toSave).await()
        scanId
    }

    fun getScansFlow(): Flow<List<ScanRecord>> = callbackFlow {
        val uid = auth.currentUser?.uid ?: run { trySend(emptyList()); close(); return@callbackFlow }
        val listener = scansCollection
            .whereEqualTo("userId", uid)
            .orderBy("timestamp", Query.Direction.DESCENDING)
            .limit(100)
            .addSnapshotListener { snap, err ->
                if (err != null) return@addSnapshotListener
                val records = snap?.documents?.mapNotNull { it.toObject(ScanRecord::class.java) } ?: emptyList()
                trySend(records)
            }
        awaitClose { listener.remove() }
    }

    suspend fun deleteScan(scanId: String): Result<Unit> = runCatching {
        scansCollection.document(scanId).delete().await()
    }

    suspend fun getDashboardStats(): DashboardStats {
        val uid = auth.currentUser?.uid ?: return DashboardStats()
        val snap = scansCollection.whereEqualTo("userId", uid).get().await()
        val records = snap.documents.mapNotNull { it.toObject(ScanRecord::class.java) }

        val total = records.size
        val healthy = records.count { it.isHealthy }
        val diseased = total - healthy
        val mostCommon = records
            .filter { !it.isHealthy }
            .groupingBy { it.diseaseName }
            .eachCount()
            .entries
            .sortedByDescending { it.value }
            .take(5)
            .map { it.key to it.value }

        return DashboardStats(
            totalScans = total,
            healthyScans = healthy,
            diseasedScans = diseased,
            mostCommonDiseases = mostCommon,
        )
    }

    private suspend fun uploadImage(uid: String, scanId: String, bitmap: Bitmap): String {
        val ref = storage.reference.child("scans/$uid/$scanId.jpg")
        val baos = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.JPEG, 85, baos)
        val bytes = baos.toByteArray()
        ref.putBytes(bytes).await()
        return ref.downloadUrl.await().toString()
    }
}

data class DashboardStats(
    val totalScans: Int = 0,
    val healthyScans: Int = 0,
    val diseasedScans: Int = 0,
    val mostCommonDiseases: List<Pair<String, Int>> = emptyList(),
)
