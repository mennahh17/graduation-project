import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class PlantClassifier {
  static const int _inputSize = 224;

  // 17-class list — alphabetical order of FILTERED PlantVillage folders
  // (Apple×4, Potato×3, Tomato×10) matching train_ds_raw.class_names exactly.
  static const List<String> _classes = [
    'Apple Scab',                    // 0  Apple___Apple_scab
    'Apple Black Rot',               // 1  Apple___Black_rot
    'Apple Cedar Apple Rust',        // 2  Apple___Cedar_apple_rust
    'Apple Healthy',                 // 3  Apple___healthy
    'Potato Early Blight',           // 4  Potato___Early_blight
    'Potato Late Blight',            // 5  Potato___Late_blight
    'Potato Healthy',                // 6  Potato___healthy
    'Tomato Bacterial Spot',         // 7  Tomato___Bacterial_spot
    'Tomato Early Blight',           // 8  Tomato___Early_blight
    'Tomato Late Blight',            // 9  Tomato___Late_blight
    'Tomato Leaf Mold',              // 10 Tomato___Leaf_Mold
    'Tomato Septoria Leaf Spot',     // 11 Tomato___Septoria_leaf_spot
    'Tomato Spider Mites',           // 12 Tomato___Spider_mites Two-spotted_spider_mite
    'Tomato Target Spot',            // 13 Tomato___Target_Spot
    'Tomato Yellow Leaf Curl Virus', // 14 Tomato___Tomato_Yellow_Leaf_Curl_Virus
    'Tomato Mosaic Virus',           // 15 Tomato___Tomato_mosaic_virus
    'Tomato Healthy',                // 16 Tomato___healthy
  ];

  // Indices within _classes per plant type.
  static const Map<String, List<int>> _plantIndices = {
    'apple':  [0, 1, 2, 3],
    'potato': [4, 5, 6],
    'tomato': [7, 8, 9, 10, 11, 12, 13, 14, 15, 16],
  };

  static const Map<String, String> _recommendations = {
    'Apple Scab':
        'Remove infected leaves and fruit. Apply fungicide (captan or myclobutanil) at bud break. Rake and dispose of fallen leaves to reduce overwintering spores.',
    'Apple Black Rot':
        'Prune and destroy infected branches and mummified fruit. Apply fungicide (captan). Improve air circulation by pruning canopy.',
    'Apple Cedar Apple Rust':
        'Apply fungicide (myclobutanil or trifloxystrobin) when orange galls appear on cedars nearby. Remove nearby cedar trees if possible.',
    'Apple Healthy':
        'Your apple tree looks healthy! Keep watering consistently, fertilize in spring, and monitor regularly for early signs of disease.',
    'Potato Early Blight':
        'Apply fungicide (chlorothalonil or mancozeb). Remove affected leaves promptly. Rotate crops annually.',
    'Potato Late Blight':
        'Apply fungicide immediately (metalaxyl or cymoxanil). Remove and destroy all infected plant material. Do not compost.',
    'Potato Healthy':
        'Your potato plant is healthy! Maintain consistent watering, hill soil around stems, and watch for early disease signs.',
    'Tomato Bacterial Spot':
        'Use copper-based bactericide spray. Remove infected foliage. Avoid overhead watering and wetting leaves.',
    'Tomato Early Blight':
        'Apply fungicide (chlorothalonil). Remove lower infected leaves. Mulch around the base to reduce soil splash.',
    'Tomato Late Blight':
        'Apply fungicide immediately (metalaxyl). Destroy severely infected plants to prevent spread to others.',
    'Tomato Leaf Mold':
        'Improve ventilation and reduce humidity. Apply fungicide (chlorothalonil) if severe. Avoid overhead watering.',
    'Tomato Septoria Leaf Spot':
        'Remove infected leaves immediately. Apply fungicide (mancozeb). Avoid overhead watering.',
    'Tomato Spider Mites':
        'Spray plants with a strong stream of water to dislodge mites. Apply neem oil or insecticidal soap. Increase humidity around plants.',
    'Tomato Target Spot':
        'Apply fungicide containing azoxystrobin. Remove infected leaves promptly. Ensure good air circulation.',
    'Tomato Yellow Leaf Curl Virus':
        'No cure — remove and destroy infected plants immediately. Control whitefly population with insecticide or yellow sticky traps.',
    'Tomato Mosaic Virus':
        'Remove and destroy infected plants immediately. Disinfect all tools with bleach solution. Control aphid populations.',
    'Tomato Healthy':
        'Your tomato plant is healthy! Continue regular watering, stake tall stems, and monitor regularly.',
  };

  Interpreter? _interpreter;

  Future<void> _loadModel() async {
    if (_interpreter != null) return;
    final modelData =
        await rootBundle.load('assets/models/plant_disease_model.tflite');
    _interpreter = Interpreter.fromBuffer(modelData.buffer.asUint8List());
  }

  String _detectPlantType(String plantName) {
    final name = plantName.toLowerCase();
    if (name.contains('apple')  || name.contains('تفاح'))  return 'apple';
    if (name.contains('potato') || name.contains('بطاطس')) return 'potato';
    if (name.contains('tomato') || name.contains('طماطم')) return 'tomato';
    return 'all';
  }

  Float32List _preprocessImage(img.Image source) {
    final resized = img.copyResize(
      source,
      width: _inputSize,
      height: _inputSize,
      interpolation: img.Interpolation.linear,
    );

    final buffer = Float32List(_inputSize * _inputSize * 3);
    int idx = 0;
    for (int y = 0; y < _inputSize; y++) {
      for (int x = 0; x < _inputSize; x++) {
        final pixel = resized.getPixel(x, y);
        // EfficientNetB0 TFLite includes internal Rescaling(1/255) — feed raw [0,255]
        buffer[idx++] = pixel.r.toDouble();
        buffer[idx++] = pixel.g.toDouble();
        buffer[idx++] = pixel.b.toDouble();
      }
    }
    return buffer;
  }

  List<double> _runInference(Float32List inputBuffer) {
    final input = inputBuffer.reshape([1, _inputSize, _inputSize, 3]);
    // اقرأ حجم الـ output من الـ model نفسه عشان يتطابق دايماً
    final outputShape = _interpreter!.getOutputTensor(0).shape;
    final numOutputs  = outputShape[1];
    final output = [List<double>.filled(numOutputs, 0.0)];
    _interpreter!.run(input, output);
    return output[0];
  }

  Future<Map<String, dynamic>> classify(
    File imageFile, {
    String plantName = '',
  }) async {
    await _loadModel();

    final bytes = await imageFile.readAsBytes();
    final rawImage = img.decodeImage(Uint8List.fromList(bytes));
    if (rawImage == null) throw Exception('Could not decode image');

    final selectedPlantType = _detectPlantType(plantName);

    // Run inference on original image + horizontal flip, average results
    final scores1 = _runInference(_preprocessImage(rawImage));
    final scores2 = _runInference(_preprocessImage(img.flipHorizontal(rawImage)));

    // Use model output length — must match _classes.length (both = 17)
    final int n = scores1.length;
    assert(n == _classes.length,
        'Model outputs $n classes but _classes has ${_classes.length}');
    final scores = List<double>.generate(n, (i) => (scores1[i] + scores2[i]) / 2.0);

    // Find global best across all classes
    int globalBest = 0;
    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > scores[globalBest]) globalBest = i;
    }
    final globalConf = scores[globalBest] * 100;

    // Check plant type mismatch
    if (selectedPlantType != 'all') {
      String? detectedType;
      for (final entry in _plantIndices.entries) {
        if (entry.value.contains(globalBest)) {
          detectedType = entry.key;
          break;
        }
      }
      if (detectedType != null &&
          detectedType != selectedPlantType &&
          globalConf >= 50.0) {
        final sel = _capitalise(selectedPlantType);
        final det = _capitalise(detectedType);
        return {
          'disease': 'Wrong Plant',
          'confidence': globalConf,
          'status': 'Wrong Plant',
          'isHealthy': false,
          'recommendation': '',
          'warning':
              'The image looks like a $det plant, but you selected $sel. '
              'Please switch the plant type to $det and try again.',
        };
      }
    }

    // Find best within the selected plant's classes
    final indices = selectedPlantType != 'all'
        ? (_plantIndices[selectedPlantType] ?? List.generate(_classes.length, (i) => i))
        : List.generate(_classes.length, (i) => i);

    int bestIdx = indices.first;
    for (final i in indices) {
      if (scores[i] > scores[bestIdx]) bestIdx = i;
    }
    final confidence = scores[bestIdx] * 100;

    if (confidence < 40.0) {
      return {
        'disease': 'Uncertain',
        'confidence': confidence,
        'status': 'Uncertain',
        'isHealthy': false,
        'recommendation':
            'The image quality or angle makes it hard to diagnose accurately.\n\n'
            '📸 Tips for better results:\n'
            '• Take a close-up of a single leaf\n'
            '• Use natural daylight, avoid shadows\n'
            '• Hold the phone steady, 15–20 cm from the leaf\n'
            '• Avoid blurry or dark photos',
      };
    }

    final disease = _classes[bestIdx];
    final isHealthy = disease.toLowerCase().contains('healthy');

    return {
      'disease': disease,
      'confidence': confidence,
      'status': isHealthy ? 'Healthy' : 'Needs attention',
      'isHealthy': isHealthy,
      'recommendation': _recommendations[disease] ?? 'Consult a plant care specialist.',
    };
  }

  String _capitalise(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
  }
}
