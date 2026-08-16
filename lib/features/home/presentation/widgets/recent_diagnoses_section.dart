import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../data/models/diagnosis_history_item_model.dart';
import '../../data/services/diagnosis_service.dart';
import '../screens/diagnosis_history_screen.dart';

class RecentDiagnosesSection extends StatelessWidget {
  const RecentDiagnosesSection({super.key});

  String _shortTimeAgo(DateTime date) {
    final difference = DateTime.now().difference(date);
    if (difference.inDays > 0) return '${difference.inDays}d ago';
    if (difference.inHours > 0) return '${difference.inHours}h ago';
    if (difference.inMinutes > 0) return '${difference.inMinutes}m ago';
    return 'now';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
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
              child: Text(
                'See all',
                style: TextStyle(
                  color: Color(0xFF97B647),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),

        // ✅ StreamBuilder من Firebase بدل ValueListenableBuilder
        StreamBuilder<List<DiagnosisHistoryItemModel>>(
          stream: DiagnosisService().getDiagnosesStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(
                child: CircularProgressIndicator(color: Color(0xFF97B647)),
              );
            }

            final diagnoses = (snapshot.data ?? []).take(3).toList();

            if (diagnoses.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white54,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFF97B647), width: 1.2),
                ),
                child: Column(
                  children: [
                    Icon(Icons.search_off, size: 42, color: Color(0xFF88A63C)),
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
                      style: TextStyle(fontSize: 13, height: 1.4, color: Color(0xFF6F8F2C)),
                    ),
                  ],
                ),
              );
            }

            return SizedBox(
              height: 165,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: diagnoses.length,
                separatorBuilder: (_, __) => SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = diagnoses[index];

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
                              // ✅ صورة من Cloudinary
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: item.imageUrl.isNotEmpty
                                    ? CachedNetworkImage(
                                        imageUrl: item.imageUrl,
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.cover,
                                        errorWidget: (_, __, ___) => Icon(
                                          Icons.image_not_supported_outlined,
                                          size: 20,
                                          color: Color(0xFF97B647),
                                        ),
                                      )
                                    : Icon(
                                        Icons.image_not_supported_outlined,
                                        size: 20,
                                        color: Color(0xFF97B647),
                                      ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.plantName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2E2E2E),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Spacer(),
                        Text(
                          item.diseaseName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: item.diseaseName.toLowerCase() == 'healthy'
                                ? const Color(0xFF4CAF50)
                                : const Color(0xFF97B647),
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Confidence: ${item.confidencePercentage}',
                          style: TextStyle(fontSize: 12, color: Color(0xFF6B6B6B)),
                        ),
                        SizedBox(height: 6),
                        Text(
                          _shortTimeAgo(item.diagnosedAt),
                          style: TextStyle(fontSize: 12, color: Color(0xFF9A9A9A)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}