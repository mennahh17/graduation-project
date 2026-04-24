import 'dart:io';
import 'package:flutter/material.dart';
import '../../data/datasources/diagnosis_dummy_data.dart';
import '../../data/models/diagnosis_history_item_model.dart';
import 'diagnosis_history_screen.dart';

class DiagnosisResultScreen extends StatefulWidget {
  final String imagePath;
  final String plantName;
  final String diseaseName;
  final double confidence;
  final String status;
  final String note;

  const DiagnosisResultScreen({
    super.key,
    required this.imagePath,
    required this.plantName,
    required this.diseaseName,
    required this.confidence,
    required this.status,
    required this.note,
  });

  @override
  State<DiagnosisResultScreen> createState() => _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends State<DiagnosisResultScreen> {
  @override
  void initState() {
    super.initState();

    DiagnosisDummyData.addDiagnosis(
      DiagnosisHistoryItemModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        plantName: widget.plantName,
        diseaseName: widget.diseaseName,
        confidence: widget.confidence,
        imagePath: widget.imagePath,
        diagnosedAt: DateTime.now(),
        status: widget.status,
        note: widget.note,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      appBar: AppBar(
        title: const Text("Diagnosis Result"),
        backgroundColor: const Color(0xFF97B647),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Image.file(File(widget.imagePath)),

            const SizedBox(height: 12),

            Text(
              widget.diseaseName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            LinearProgressIndicator(
              value: widget.confidence,
              color: Colors.green,
              backgroundColor: Colors.grey[300],
            ),

            const SizedBox(height: 8),

            Text("${(widget.confidence * 100).toStringAsFixed(0)}%"),

            const SizedBox(height: 16),

            /// Description
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Leaf Spot may appear as brown or dark lesions on leaves. "
                "It can happen because of fungal infection, excess humidity, "
                "or poor air circulation around the plant.",
              ),
            ),

            const SizedBox(height: 16),

            /// Recommendations
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Recommendations",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text("• Reduce overwatering"),
                  Text("• Remove affected leaves"),
                  Text("• Improve air circulation"),
                  Text("• Keep plant in sunlight"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Back"),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DiagnosisHistoryScreen(),
                  ),
                );
              },
              child: const Text("View History"),
            ),
          ],
        ),
      ),
    );
  }
}