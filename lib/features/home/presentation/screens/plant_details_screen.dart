import 'dart:io';

import 'package:flutter/material.dart';
import 'package:grad_project/features/home/presentation/screens/add_plant_screen.dart';

import '../../data/datasources/diagnosis_dummy_data.dart';
import '../../data/datasources/plant_dummy_data.dart';
import '../../data/models/diagnosis_history_item_model.dart';
import '../../data/models/plant_model.dart';

import 'growth_tracking_screen.dart';
import 'diagnosis_result_screen.dart';

class PlantDetailsScreen extends StatelessWidget {
  final PlantModel plant;

  const PlantDetailsScreen({
    super.key,
    required this.plant,
  });

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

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

  Widget _plantImage() {
    if (plant.imagePath.startsWith('assets/')) {
      return Image.asset(
        plant.imagePath,
        width: double.infinity,
        height: 230,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _imageError();
        },
      );
    }

    return Image.file(
      File(plant.imagePath),
      width: double.infinity,
      height: 230,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _imageError();
      },
    );
  }

  Widget _imageError() {
    return Container(
      width: double.infinity,
      height: 230,
      color: Colors.white,
      child: const Icon(
        Icons.image_not_supported_outlined,
        size: 50,
        color: Color(0xFF94B447),
      ),
    );
  }

  Widget _diagnosisImage(String imagePath) {
    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        width: 62,
        height: 62,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _smallImageError();
        },
      );
    }

    return Image.file(
      File(imagePath),
      width: 62,
      height: 62,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _smallImageError();
      },
    );
  }

  Widget _smallImageError() {
    return Container(
      width: 62,
      height: 62,
      color: const Color(0xFFF5EEDB),
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: Color(0xFF94B447),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Plant'),
          content: Text('Are you sure you want to delete ${plant.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('No'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Yes'),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await PlantDummyData.deletePlant(plant.id);

      if (!context.mounted) return;
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF94B447),
        title: Text(
          plant.name,
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: () => _confirmDelete(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: _plantImage(),
            ),

            const SizedBox(height: 20),

            Text(
              plant.name,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E2E2E),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Planted at: ${_formatDate(plant.plantedAt)}',
              style: const TextStyle(
                color: Color(0xFF6F8F2C),
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 18),

            _infoCard(
              title: 'Description',
              text: plant.description.isEmpty
                  ? 'No description added.'
                  : plant.description,
            ),

            const SizedBox(height: 14),

            _infoCard(
              title: 'Notes',
              text: plant.notes.isEmpty ? 'No notes added.' : plant.notes,
            ),

            const SizedBox(height: 22),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddPlantScreen(
                        plantId: plant.id,
                        initialPlantName: plant.name,
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white,
                ),
                label: const Text(
                  'Diagnose Plant',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF94B447),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GrowthTrackingScreen(plant: plant),
                    ),
                  );
                },
                icon: const Icon(Icons.timeline),
                label: const Text('Growth Tracking'),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Plant Diagnoses',
              style: TextStyle(
                color: Color(0xFF6F8F2C),
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            ValueListenableBuilder<List<DiagnosisHistoryItemModel>>(
              valueListenable: DiagnosisDummyData.diagnosesNotifier,
              builder: (context, diagnoses, _) {
                final plantDiagnoses = diagnoses
                    .where((diagnosis) => diagnosis.plantId == plant.id)
                    .toList();

                if (plantDiagnoses.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'No diagnoses for this plant yet.',
                      style: TextStyle(
                        color: Color(0xFF6F8F2C),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }

                return Column(
                  children: plantDiagnoses.map((diagnosis) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DiagnosisResultScreen(
                              plantId: diagnosis.plantId,
                              imagePath: diagnosis.imagePath,
                              plantName: diagnosis.plantName,
                              diseaseName: diagnosis.diseaseName,
                              confidence: diagnosis.confidence,
                              status: diagnosis.status,
                              note: diagnosis.note,
                              fromHistory: true,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _diagnosisImage(diagnosis.imagePath),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    diagnosis.diseaseName,
                                    style: const TextStyle(
                                      color: Color(0xFF94B447),
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    'Confidence: ${diagnosis.confidencePercentage}',
                                    style: const TextStyle(
                                      color: Color(0xFF6B6B6B),
                                      fontSize: 12,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    _shortTimeAgo(diagnosis.diagnosedAt),
                                    style: const TextStyle(
                                      color: Color(0xFF9A9A9A),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: Color(0xFF94B447),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard({
    required String title,
    required String text,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF94B447),
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Color(0xFF444444),
            ),
          ),
        ],
      ),
    );
  }
}