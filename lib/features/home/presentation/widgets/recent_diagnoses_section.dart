import 'dart:io';
import 'package:flutter/material.dart';
import '../../data/datasources/diagnosis_dummy_data.dart';
import '../../data/models/diagnosis_history_item_model.dart';
import '../screens/diagnosis_history_screen.dart';

class RecentDiagnosesSection extends StatelessWidget {
  const RecentDiagnosesSection({super.key});

  String _shortTimeAgo(DateTime date) {
    final difference = DateTime.now().difference(date);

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
    return ValueListenableBuilder<List<DiagnosisHistoryItemModel>>(
      valueListenable: DiagnosisDummyData.diagnosesNotifier,
      builder: (context, diagnoses, _) {
        final recentDiagnoses = diagnoses.take(3).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Recent Diagnoses',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF88A63C),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DiagnosisHistoryScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'See all',
                    style: TextStyle(
                      color: Color(0xFF97B647),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            recentDiagnoses.isEmpty
                ? Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white54,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF97B647),
                        width: 1.2,
                      ),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.search_off,
                          size: 42,
                          color: Color(0xFF88A63C),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'No diagnoses yet',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6F8F2C),
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Scan your plant to detect diseases and see results here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: Color(0xFF6F8F2C),
                          ),
                        ),
                      ],
                    ),
                  )
                : SizedBox(
                    height: 165,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recentDiagnoses.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final item = recentDiagnoses[index];

                        return Container(
                          width: 220,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: const Color(0xFFF5EEDB),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: Image.file(
                                        File(item.imagePath),
                                        width: 28,
                                        height: 28,
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return const Icon(
                                            Icons.image_not_supported_outlined,
                                            size: 20,
                                            color: Color(0xFF97B647),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      item.plantName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF2E2E2E),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Text(
                                item.diseaseName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color:
                                      item.diseaseName.toLowerCase() == 'healthy'
                                          ? const Color(0xFF4CAF50)
                                          : const Color(0xFF97B647),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Confidence: ${item.confidencePercentage}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF6B6B6B),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _shortTimeAgo(item.diagnosedAt),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9A9A9A),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
          ],
        );
      },
    );
  }
}