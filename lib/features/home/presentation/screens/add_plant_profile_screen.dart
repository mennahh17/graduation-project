import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grad_project/core/widgets/app_notify.dart';

import '../../data/services/plant_service.dart';

class AddPlantProfileScreen extends StatefulWidget {
  final String? initialName;
  const AddPlantProfileScreen({super.key, this.initialName});

  @override
  State<AddPlantProfileScreen> createState() =>
      _AddPlantProfileScreenState();
}

class _AddPlantProfileScreenState
    extends State<AddPlantProfileScreen> {
  late final nameController = TextEditingController(text: widget.initialName ?? '');
  final descriptionController = TextEditingController();
  final notesController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  String? selectedImagePath;
  bool _isSaving = false;

  Future<void> _pickImage(ImageSource source) async {
    final XFile? pickedImage = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (pickedImage != null) {
      setState(() {
        selectedImagePath = pickedImage.path;
      });
    }
  }

  Future<void> _savePlant() async {
    if (nameController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter plant name and description'),
        ),
      );
      return;
    }

    // ✅ validation للصورة
    if (selectedImagePath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a plant photo'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      await PlantService().addPlant(
        name: nameController.text.trim(),
        description: descriptionController.text.trim(),
        notes: notesController.text.trim(),
        localImagePath: selectedImagePath,
      );

      if (mounted) {
        AppNotify.success(context, '${nameController.text.trim()} added to your garden! 🌱', title: 'Plant Saved!');
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        AppNotify.error(context, 'Failed to save: ${e.toString().length > 60 ? e.toString().substring(0, 60) : e}', title: 'Error');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F7EE),
      body: Column(
        children: [
          // Gradient header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2D6A4F), Color(0xFF52B788)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Stack(
              children: [
                Positioned(right: -10, top: -5,
                    child: Icon(Icons.local_florist_rounded, size: 100,
                        color: Colors.white.withValues(alpha: 0.09))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                      ),
                    ),
                    SizedBox(height: 14),
                    Text('Add New Plant 🌱',
                        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Track and care for your plants',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),

          // Form
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 4),

                  // Image section
                  GestureDetector(
                    onTap: () => _showImagePicker(context),
                    child: Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: selectedImagePath == null ? const Color(0xFFD8F3DC) : null,
                        borderRadius: BorderRadius.circular(20),
                        border: selectedImagePath == null
                            ? Border.all(color: const Color(0xFF52B788), width: 1.5, style: BorderStyle.solid)
                            : null,
                        boxShadow: selectedImagePath != null
                            ? [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4))]
                            : null,
                      ),
                      child: selectedImagePath == null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF52B788).withValues(alpha: 0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.add_photo_alternate_outlined,
                                      size: 40, color: Color(0xFF2D6A4F)),
                                ),
                                SizedBox(height: 12),
                                Text('Tap to add plant photo',
                                    style: TextStyle(color: Color(0xFF2D6A4F), fontWeight: FontWeight.w600, fontSize: 15)),
                                SizedBox(height: 4),
                                Text('Camera or Gallery',
                                    style: TextStyle(color: Color(0xFF7A8C82), fontSize: 12)),
                              ],
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.file(File(selectedImagePath!), fit: BoxFit.cover),
                                  Positioned(
                                    bottom: 10, right: 10,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: const BoxDecoration(
                                          color: Colors.white, shape: BoxShape.circle),
                                      child: Icon(Icons.edit_rounded,
                                          color: Color(0xFF2D6A4F), size: 18),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),

                  SizedBox(height: 14),

                  // Camera/Gallery buttons
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _pickImage(ImageSource.camera),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD8F3DC),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.camera_alt_outlined, color: Color(0xFF2D6A4F), size: 20),
                                SizedBox(width: 8),
                                Text('Camera', style: TextStyle(color: Color(0xFF2D6A4F), fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => _pickImage(ImageSource.gallery),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD8F3DC),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.photo_library_outlined, color: Color(0xFF2D6A4F), size: 20),
                                SizedBox(width: 8),
                                Text('Gallery', style: TextStyle(color: Color(0xFF2D6A4F), fontWeight: FontWeight.w600)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 22),

                  Text('Plant Name', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1B3A2D), fontSize: 14)),
                  SizedBox(height: 8),
                  TextField(
                    controller: nameController,
                    style: TextStyle(fontSize: 14, color: Color(0xFF1B3A2D)),
                    decoration: InputDecoration(
                      hintText: 'e.g. My Tomato Plant',
                      hintStyle: TextStyle(color: Color(0xFF7A8C82), fontSize: 14),
                      prefixIcon: Icon(Icons.local_florist_outlined, color: Color(0xFF7A8C82), size: 20),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFD8F3DC), width: 1.2)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF52B788), width: 1.5)),
                    ),
                  ),

                  SizedBox(height: 16),

                  Text('Description', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1B3A2D), fontSize: 14)),
                  SizedBox(height: 8),
                  TextField(
                    controller: descriptionController,
                    maxLines: 3,
                    style: TextStyle(fontSize: 14, color: Color(0xFF1B3A2D)),
                    decoration: InputDecoration(
                      hintText: 'Describe your plant...',
                      hintStyle: TextStyle(color: Color(0xFF7A8C82), fontSize: 14),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFD8F3DC), width: 1.2)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF52B788), width: 1.5)),
                    ),
                  ),

                  SizedBox(height: 16),

                  Text('Notes (optional)', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1B3A2D), fontSize: 14)),
                  SizedBox(height: 8),
                  TextField(
                    controller: notesController,
                    maxLines: 3,
                    style: TextStyle(fontSize: 14, color: Color(0xFF1B3A2D)),
                    decoration: InputDecoration(
                      hintText: 'Any care tips or notes...',
                      hintStyle: TextStyle(color: Color(0xFF7A8C82), fontSize: 14),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(16),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFFD8F3DC), width: 1.2)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF52B788), width: 1.5)),
                    ),
                  ),

                  SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _savePlant,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2D6A4F),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      child: _isSaving
                          ? SizedBox(width: 22, height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.local_florist_rounded, size: 20),
                                SizedBox(width: 8),
                                Text('Save Plant', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                              ],
                            ),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showImagePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
              SizedBox(height: 16),
              Text('Add Photo', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1B3A2D))),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: GestureDetector(
                    onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(color: const Color(0xFFD8F3DC), borderRadius: BorderRadius.circular(16)),
                      child: Column(children: [
                        Icon(Icons.camera_alt_rounded, color: Color(0xFF2D6A4F), size: 28),
                        SizedBox(height: 6),
                        Text('Camera', style: TextStyle(color: Color(0xFF2D6A4F), fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  )),
                  SizedBox(width: 12),
                  Expanded(child: GestureDetector(
                    onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(color: const Color(0xFFD8F3DC), borderRadius: BorderRadius.circular(16)),
                      child: Column(children: [
                        Icon(Icons.photo_library_rounded, color: Color(0xFF2D6A4F), size: 28),
                        SizedBox(height: 6),
                        Text('Gallery', style: TextStyle(color: Color(0xFF2D6A4F), fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  )),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}