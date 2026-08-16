package com.plantx.disease.ml

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import org.tensorflow.lite.Interpreter
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.nio.MappedByteBuffer
import java.nio.channels.FileChannel
import javax.inject.Inject
import javax.inject.Singleton
import kotlin.math.exp

@Singleton
class PlantDiseaseClassifier @Inject constructor(
    @ApplicationContext private val context: Context
) {
    private var interpreter: Interpreter? = null
    private val inputSize  = 224
    private val numClasses = 17

    val classNames = listOf(
        "Apple Scab", "Apple Black Rot", "Apple Cedar Apple Rust", "Apple Healthy",
        "Potato Early Blight", "Potato Late Blight", "Potato Healthy",
        "Tomato Bacterial Spot", "Tomato Early Blight", "Tomato Late Blight",
        "Tomato Leaf Mold", "Tomato Septoria Leaf Spot", "Tomato Spider Mites",
        "Tomato Target Spot", "Tomato Yellow Leaf Curl Virus",
        "Tomato Mosaic Virus", "Tomato Healthy",
    )

    // ── Init ───────────────────────────────────────────────────────────────────
    fun initialize() {
        if (interpreter != null) return
        val model = loadModelFile()
        val options = Interpreter.Options().apply {
            numThreads = 4
            useXNNPACK = true
        }
        interpreter = Interpreter(model, options)
    }

    private fun loadModelFile(): MappedByteBuffer {
        val fd = context.assets.openFd("models/plant_disease_model.tflite")
        val stream = FileInputStream(fd.fileDescriptor)
        val channel = stream.channel
        return channel.map(FileChannel.MapMode.READ_ONLY, fd.startOffset, fd.declaredLength)
    }

    // ── Classify ───────────────────────────────────────────────────────────────
    suspend fun classify(bitmap: Bitmap): ClassificationResult = withContext(Dispatchers.Default) {
        initialize()

        val input = preprocessBitmap(bitmap)
        val output = Array(1) { FloatArray(numClasses) }
        interpreter!!.run(input, output)

        val scores = softmax(output[0])

        // Test-time augmentation: also run horizontal flip
        val flipped = Bitmap.createBitmap(bitmap, 0, 0, bitmap.width, bitmap.height,
            android.graphics.Matrix().apply { preScale(-1f, 1f) }, true)
        val inputFlip = preprocessBitmap(flipped)
        val outputFlip = Array(1) { FloatArray(numClasses) }
        interpreter!!.run(inputFlip, outputFlip)
        val scoresFlip = softmax(outputFlip[0])

        val avgScores = FloatArray(numClasses) { i -> (scores[i] + scoresFlip[i]) / 2f }

        val bestIdx  = avgScores.indices.maxByOrNull { avgScores[it] } ?: 0
        val confidence = avgScores[bestIdx] * 100f

        val topPredictions = avgScores.indices
            .sortedByDescending { avgScores[it] }
            .take(5)
            .map { idx -> Pair(classNames[idx], avgScores[idx] * 100f) }

        ClassificationResult(
            classIndex  = bestIdx,
            className   = classNames[bestIdx],
            confidence  = confidence,
            allScores   = avgScores,
            topPredictions = topPredictions,
        )
    }

    // ── Preprocessing ──────────────────────────────────────────────────────────
    private fun preprocessBitmap(bitmap: Bitmap): ByteBuffer {
        val scaled = Bitmap.createScaledBitmap(bitmap, inputSize, inputSize, true)
        val buf = ByteBuffer.allocateDirect(1 * inputSize * inputSize * 3 * 4)
        buf.order(ByteOrder.nativeOrder())
        buf.rewind()

        val pixels = IntArray(inputSize * inputSize)
        scaled.getPixels(pixels, 0, inputSize, 0, 0, inputSize, inputSize)

        for (pixel in pixels) {
            val r = ((pixel shr 16) and 0xFF) / 127.5f - 1f   // MobileNetV2 [-1,1]
            val g = ((pixel shr  8) and 0xFF) / 127.5f - 1f
            val b = ((pixel       ) and 0xFF) / 127.5f - 1f
            buf.putFloat(r); buf.putFloat(g); buf.putFloat(b)
        }
        return buf
    }

    // ── Softmax ────────────────────────────────────────────────────────────────
    private fun softmax(logits: FloatArray): FloatArray {
        val maxVal = logits.max()
        val exp = logits.map { exp((it - maxVal).toDouble()).toFloat() }
        val sum = exp.sum()
        return exp.map { it / sum }.toFloatArray()
    }

    fun dispose() { interpreter?.close(); interpreter = null }
}

data class ClassificationResult(
    val classIndex: Int,
    val className: String,
    val confidence: Float,
    val allScores: FloatArray,
    val topPredictions: List<Pair<String, Float>>,
)
