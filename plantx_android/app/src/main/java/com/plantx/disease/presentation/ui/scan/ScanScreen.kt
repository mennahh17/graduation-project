package com.plantx.disease.presentation.ui.scan

import android.Manifest
import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.camera.core.*
import androidx.camera.lifecycle.ProcessCameraProvider
import androidx.camera.view.PreviewView
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.*
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalLifecycleOwner
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.core.content.ContextCompat
import androidx.hilt.navigation.compose.hiltViewModel
import com.google.accompanist.permissions.*
import com.plantx.disease.domain.model.UiState
import com.plantx.disease.presentation.theme.GreenPrimary
import java.io.InputStream
import java.util.concurrent.Executors

@OptIn(ExperimentalPermissionsApi::class)
@Composable
fun ScanScreen(
    modifier: Modifier = Modifier,
    vm: ScanViewModel = hiltViewModel(),
    onResultReady: (String) -> Unit,
    onBack: () -> Unit,
) {
    val cameraPermission = rememberPermissionState(Manifest.permission.CAMERA)
    val context = LocalContext.current
    val state by vm.diagnosisState.collectAsState()

    LaunchedEffect(state) {
        if (state is UiState.Success) {
            val (scanId, _) = (state as UiState.Success).data
            vm.reset()
            onResultReady(scanId)
        }
    }

    // Gallery launcher
    val galleryLauncher = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { uri ->
        uri?.let { loadBitmapFromUri(context, it)?.let { bmp -> vm.diagnose(bmp) } }
    }

    Box(modifier = modifier.fillMaxSize()) {
        if (cameraPermission.status.isGranted) {
            CameraPreview(
                onPhotoTaken = { bmp -> vm.diagnose(bmp) }
            )
        } else {
            Column(
                Modifier.fillMaxSize().background(MaterialTheme.colorScheme.background),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center,
            ) {
                Text("📷", style = MaterialTheme.typography.displayLarge)
                Spacer(Modifier.height(16.dp))
                Text("Camera permission required", style = MaterialTheme.typography.titleLarge)
                Spacer(Modifier.height(8.dp))
                Button(onClick = { cameraPermission.launchPermissionRequest() }) {
                    Text("Grant Permission")
                }
            }
        }

        // Overlay controls
        Column(
            modifier = Modifier.fillMaxSize().padding(16.dp),
            verticalArrangement = Arrangement.SpaceBetween,
        ) {
            // Top bar
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                IconButton(
                    onClick = onBack,
                    modifier = Modifier.background(Color.Black.copy(alpha = 0.4f), CircleShape),
                ) { Icon(Icons.Default.ArrowBack, "Back", tint = Color.White) }

                IconButton(
                    onClick = { galleryLauncher.launch("image/*") },
                    modifier = Modifier.background(Color.Black.copy(alpha = 0.4f), CircleShape),
                ) { Icon(Icons.Default.PhotoLibrary, "Gallery", tint = Color.White) }
            }

            // Scan frame guide
            Box(Modifier.fillMaxWidth(), contentAlignment = Alignment.Center) {
                ScanFrame()
            }

            // Bottom info
            Card(
                modifier = Modifier.fillMaxWidth(),
                colors = CardDefaults.cardColors(containerColor = Color.Black.copy(alpha = 0.6f)),
                shape = RoundedCornerShape(16.dp),
            ) {
                Text(
                    "Position a leaf within the frame",
                    modifier = Modifier.padding(16.dp),
                    color = Color.White,
                    style = MaterialTheme.typography.bodyMedium,
                )
            }
        }

        // Loading overlay
        if (state is UiState.Loading) {
            Box(
                Modifier.fillMaxSize().background(Color.Black.copy(alpha = 0.7f)),
                contentAlignment = Alignment.Center,
            ) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    CircularProgressIndicator(color = GreenPrimary, strokeWidth = 4.dp)
                    Spacer(Modifier.height(16.dp))
                    Text("Analyzing leaf...", color = Color.White, style = MaterialTheme.typography.titleMedium)
                }
            }
        }

        if (state is UiState.Error) {
            val msg = (state as UiState.Error).message
            Snackbar(modifier = Modifier.align(Alignment.BottomCenter).padding(16.dp)) {
                Text(msg)
            }
        }
    }
}

@Composable
private fun ScanFrame() {
    val borderColor = GreenPrimary
    Box(modifier = Modifier.size(280.dp)) {
        // Corner markers
        listOf(
            Alignment.TopStart, Alignment.TopEnd, Alignment.BottomStart, Alignment.BottomEnd
        ).forEach { alignment ->
            Box(
                modifier = Modifier
                    .size(40.dp)
                    .align(alignment)
                    .background(
                        Brush.linearGradient(listOf(GreenPrimary, GreenPrimary)),
                        shape = when (alignment) {
                            Alignment.TopStart    -> RoundedCornerShape(topStart = 8.dp)
                            Alignment.TopEnd      -> RoundedCornerShape(topEnd = 8.dp)
                            Alignment.BottomStart -> RoundedCornerShape(bottomStart = 8.dp)
                            else                  -> RoundedCornerShape(bottomEnd = 8.dp)
                        }
                    )
            )
        }
    }
}

@Composable
private fun CameraPreview(onPhotoTaken: (Bitmap) -> Unit) {
    val context = LocalContext.current
    val lifecycleOwner = LocalLifecycleOwner.current
    var imageCapture: ImageCapture? by remember { mutableStateOf(null) }
    val executor = remember { Executors.newSingleThreadExecutor() }

    Box(modifier = Modifier.fillMaxSize()) {
        AndroidView(
            factory = { ctx ->
                val previewView = PreviewView(ctx)
                val cameraProviderFuture = ProcessCameraProvider.getInstance(ctx)
                cameraProviderFuture.addListener({
                    val cameraProvider = cameraProviderFuture.get()
                    val preview = Preview.Builder().build().also {
                        it.setSurfaceProvider(previewView.surfaceProvider)
                    }
                    val capture = ImageCapture.Builder()
                        .setCaptureMode(ImageCapture.CAPTURE_MODE_MINIMIZE_LATENCY)
                        .build()
                    imageCapture = capture
                    try {
                        cameraProvider.unbindAll()
                        cameraProvider.bindToLifecycle(lifecycleOwner, CameraSelector.DEFAULT_BACK_CAMERA, preview, capture)
                    } catch (_: Exception) {}
                }, ContextCompat.getMainExecutor(ctx))
                previewView
            },
            modifier = Modifier.fillMaxSize()
        )

        // Capture button
        Box(Modifier.fillMaxSize(), contentAlignment = Alignment.BottomCenter) {
            Spacer(Modifier.height(120.dp))
            Box(modifier = Modifier.padding(bottom = 80.dp)) {
                IconButton(
                    onClick = {
                        imageCapture?.takePicture(executor, object : ImageCapture.OnImageCapturedCallback() {
                            override fun onCaptureSuccess(image: ImageProxy) {
                                val bitmap = image.toBitmap()
                                image.close()
                                onPhotoTaken(bitmap)
                            }
                        })
                    },
                    modifier = Modifier
                        .size(72.dp)
                        .background(Color.White, CircleShape),
                ) {
                    Icon(Icons.Default.CameraAlt, "Capture", tint = GreenPrimary, modifier = Modifier.size(36.dp))
                }
            }
        }
    }
}

private fun loadBitmapFromUri(context: Context, uri: Uri): Bitmap? {
    return try {
        val stream: InputStream? = context.contentResolver.openInputStream(uri)
        BitmapFactory.decodeStream(stream)
    } catch (_: Exception) { null }
}
