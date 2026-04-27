import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/datasources/growth_tracking_dummy_data.dart';
import '../../data/models/growth_tracking_item_model.dart';
import '../../data/models/plant_model.dart';

class GrowthTrackingScreen extends StatefulWidget {
  final PlantModel plant;

  const GrowthTrackingScreen({
    super.key,
    required this.plant,
  });

  @override
  State<GrowthTrackingScreen> createState() => _GrowthTrackingScreenState();
}

class _GrowthTrackingScreenState extends State<GrowthTrackingScreen> {
  final TextEditingController noteController = TextEditingController();
  File? selectedImage;

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);

    if (image != null) {
      setState(() {
        selectedImage = File(image.path);
      });
    }
  }

  Future<void> _addGrowthUpdate() async {
    if (selectedImage == null || noteController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add image and note'),
        ),
      );
      return;
    }

    final item = GrowthTrackingItemModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      plantId: widget.plant.id,
      imagePath: selectedImage!.path,
      note: noteController.text.trim(),
      createdAt: DateTime.now(),
    );

    await GrowthTrackingDummyData.addGrowthItem(item);

    noteController.clear();

    setState(() {
      selectedImage = null;
    });
  }

  Widget _growthImage(String imagePath) {
    if (imagePath.startsWith('assets/')) {
      return Image.asset(
        imagePath,
        width: 85,
        height: 85,
        fit: BoxFit.cover,
      );
    }

    return Image.file(
      File(imagePath),
      width: 85,
      height: 85,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 85,
          height: 85,
          color: const Color(0xFFF5EEDB),
          child: const Icon(
            Icons.image_not_supported_outlined,
            color: Color(0xFF94B447),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color green = Color(0xFF94B447);
    const Color beige = Color(0xFFF5EEDB);

    return Scaffold(
      backgroundColor: beige,
      appBar: AppBar(
        backgroundColor: green,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          '${widget.plant.name} Growth',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Growth Update',
              style: TextStyle(
                color: Color(0xFF6F8F2C),
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            GestureDetector(
              onTap: () => _pickImage(ImageSource.gallery),
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: green),
                ),
                child: selectedImage == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_a_photo_outlined,
                            color: green,
                            size: 46,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Add plant growth photo',
                            style: TextStyle(
                              color: green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Image.file(
                          selectedImage!,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Gallery'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Growth note',
                hintText: 'Example: New leaves appeared today',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addGrowthUpdate,
                icon: const Icon(Icons.save_outlined, color: Colors.white),
                label: const Text(
                  'Save Growth Update',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),

            const SizedBox(height: 28),

            const Text(
              'Growth Timeline',
              style: TextStyle(
                color: Color(0xFF6F8F2C),
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            ValueListenableBuilder<List<GrowthTrackingItemModel>>(
              valueListenable: GrowthTrackingDummyData.growthNotifier,
              builder: (context, items, _) {
                final plantItems = items
                    .where((item) => item.plantId == widget.plant.id)
                    .toList();

                if (plantItems.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'No growth updates yet.\nAdd your first update to track plant progress.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF6F8F2C),
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  );
                }

                return Column(
                  children: plantItems.map((item) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: _growthImage(item.imagePath),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _formatDate(item.createdAt),
                                  style: const TextStyle(
                                    color: green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 6),

                                Text(
                                  item.note,
                                  style: const TextStyle(
                                    color: Color(0xFF444444),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            onPressed: () {
                              GrowthTrackingDummyData.deleteGrowthItem(item.id);
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                          ),
                        ],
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
}