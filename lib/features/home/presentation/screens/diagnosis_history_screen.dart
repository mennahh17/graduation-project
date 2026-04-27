import 'dart:io';
import 'package:flutter/material.dart';
import '../../data/datasources/diagnosis_dummy_data.dart';
import '../../data/models/diagnosis_history_item_model.dart';
import 'diagnosis_result_screen.dart';

class DiagnosisHistoryScreen extends StatelessWidget {
  DiagnosisHistoryScreen({super.key});

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'now';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5EEDB),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Diagnosis History',
          style: TextStyle(
            color: Color(0xFF2E2E2E),
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF2E2E2E)),
      ),
      body: ValueListenableBuilder<List<DiagnosisHistoryItemModel>>(
        valueListenable: DiagnosisDummyData.diagnosesNotifier,
        builder: (context, diagnoses, _) {
          if (diagnoses.isEmpty) {
            return const Center(
              child: Text(
                'No diagnosis history yet',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF6F8F2C),
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: diagnoses.length,
            itemBuilder: (context, index) {
              final item = diagnoses[index];

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DiagnosisResultScreen(
                        imagePath: item.imagePath,
                        plantName: item.plantName,
                        diseaseName: item.diseaseName,
                        confidence: item.confidence,
                        status: item.status,
                        note: item.note,
                        fromHistory: true,
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(
                          File(item.imagePath),
                          width: 70,
                          height: 70,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 70,
                              height: 70,
                              color: const Color(0xFFF5EEDB),
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                color: Color(0xFF97B647),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.plantName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Color(0xFF2E2E2E),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.diseaseName,
                              style: TextStyle(
                                fontSize: 14,
                                color:
                                    item.diseaseName.toLowerCase() == 'healthy'
                                        ? const Color(0xFF4CAF50)
                                        : const Color(0xFF97B647),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Confidence: ${item.confidencePercentage}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B6B6B),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatDate(item.diagnosedAt),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF9A9A9A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}