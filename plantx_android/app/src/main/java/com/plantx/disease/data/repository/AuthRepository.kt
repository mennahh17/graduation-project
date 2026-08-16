package com.plantx.disease.data.repository

import android.content.Context
import com.google.android.gms.auth.api.signin.GoogleSignIn
import com.google.android.gms.auth.api.signin.GoogleSignInOptions
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.auth.FirebaseUser
import com.google.firebase.auth.GoogleAuthProvider
import com.google.firebase.firestore.FirebaseFirestore
import com.plantx.disease.domain.model.User
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.channels.awaitClose
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.callbackFlow
import kotlinx.coroutines.tasks.await
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class AuthRepository @Inject constructor(
    private val auth: FirebaseAuth,
    private val firestore: FirebaseFirestore,
    @ApplicationContext private val context: Context,
) {
    val currentUser: FirebaseUser? get() = auth.currentUser
    val isLoggedIn: Boolean get() = auth.currentUser != null

    fun authStateFlow(): Flow<FirebaseUser?> = callbackFlow {
        val listener = FirebaseAuth.AuthStateListener { trySend(it.currentUser) }
        auth.addAuthStateListener(listener)
        awaitClose { auth.removeAuthStateListener(listener) }
    }

    suspend fun signInWithEmail(email: String, password: String): Result<FirebaseUser> =
        runCatching {
            auth.signInWithEmailAndPassword(email, password).await().user!!
        }

    suspend fun registerWithEmail(name: String, email: String, password: String): Result<FirebaseUser> =
        runCatching {
            val result = auth.createUserWithEmailAndPassword(email, password).await()
            val user = result.user!!
            createUserDocument(user.uid, name, email, user.photoUrl?.toString() ?: "")
            user
        }

    suspend fun signInWithGoogle(idToken: String): Result<FirebaseUser> =
        runCatching {
            val credential = GoogleAuthProvider.getCredential(idToken, null)
            val result = auth.signInWithCredential(credential).await()
            val user = result.user!!
            if (result.additionalUserInfo?.isNewUser == true) {
                createUserDocument(user.uid, user.displayName ?: "", user.email ?: "", user.photoUrl?.toString() ?: "")
            }
            user
        }

    suspend fun sendPasswordReset(email: String): Result<Unit> =
        runCatching { auth.sendPasswordResetEmail(email).await() }

    fun signOut() = auth.signOut()

    suspend fun getUserProfile(uid: String): Result<User> = runCatching {
        val doc = firestore.collection("users").document(uid).get().await()
        doc.toObject(User::class.java) ?: User(uid = uid)
    }

    suspend fun updateUserProfile(uid: String, name: String, photoUrl: String): Result<Unit> =
        runCatching {
            firestore.collection("users").document(uid)
                .update(mapOf("name" to name, "photoUrl" to photoUrl)).await()
        }

    private suspend fun createUserDocument(uid: String, name: String, email: String, photoUrl: String) {
        val user = User(uid = uid, name = name, email = email, photoUrl = photoUrl)
        firestore.collection("users").document(uid).set(user).await()
    }

    suspend fun incrementScanCount(uid: String, isHealthy: Boolean) {
        val field = if (isHealthy) "healthyScans" else "diseasedScans"
        firestore.collection("users").document(uid)
            .update(
                mapOf(
                    "totalScans" to com.google.firebase.firestore.FieldValue.increment(1),
                    field to com.google.firebase.firestore.FieldValue.increment(1),
                )
            ).await()
    }
}
