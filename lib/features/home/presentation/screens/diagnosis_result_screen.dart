import 'dart:io';
import 'package:flutter/material.dart';
import '../../data/datasources/diagnosis_dummy_data.dart';
import '../../data/models/diagnosis_history_item_model.dart';
import 'diagnosis_history_screen.dart';

class DiagnosisResultScreen extends StatefulWidget {
  final String? plantId;
  final String imagePath;
  final String plantName;
  final String diseaseName;
  final double confidence;
  final String status;
  final String note;
  final bool fromHistory;

  const DiagnosisResultScreen({
    super.key,
    this.plantId,
    required this.imagePath,
    required this.plantName,
    required this.diseaseName,
    required this.confidence,
    required this.status,
    required this.note,
    this.fromHistory = false,
  });

  @override
  State<DiagnosisResultScreen> createState() =>
      _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends State<DiagnosisResultScreen> {
  bool _saved = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_saved || widget.fromHistory) return;

      await DiagnosisDummyData.addDiagnosis(
        DiagnosisHistoryItemModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          plantId: widget.plantId,
          plantName: widget.plantName,
          diseaseName: widget.diseaseName,
          confidence: widget.confidence,
          imagePath: widget.imagePath,
          diagnosedAt: DateTime.now(),
          status: widget.status,
          note: widget.note,
        ),
      );

      _saved = true;
    });
  }

  void _goBackToHome() {
    if (widget.fromHistory) {
      Navigator.pop(context);
      return;
    }

    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      appBar: AppBar(
        title: const Text("Diagnosis Result"),
        backgroundColor: const Color(0xFF97B647),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _goBackToHome,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(widget.imagePath),
                width: double.infinity,
                height: 260,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.plantName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.diseaseName,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF97B647),
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: widget.confidence,
              color: const Color(0xFF97B647),
              backgroundColor: Colors.grey[300],
              minHeight: 8,
            ),
            const SizedBox(height: 8),
            Text(
              "Confidence: ${(widget.confidence * 100).toStringAsFixed(0)}%",
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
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
            Container(
              width: double.infinity,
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
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _goBackToHome,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF97B647),
                ),
                child: Text(
                  widget.fromHistory ? "Back to History" : "Back to Home",
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (!widget.fromHistory)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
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
              ),
          ],
        ),
      ),
    );
  }
}