import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class AddPlantNoteScreen extends StatefulWidget {
  const AddPlantNoteScreen({super.key});

  @override
  State<AddPlantNoteScreen> createState() => _AddPlantNoteScreenState();
}

class _AddPlantNoteScreenState extends State<AddPlantNoteScreen> {
  File? selectedImage;
  final TextEditingController noteController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  Future<void> pickImage() async {
    final pickedFile =
        await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        selectedImage = File(pickedFile.path);
      });
    }
  }

  void submit() {
    if (selectedImage == null && noteController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add image or note first'),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Plant added successfully'),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              /// Top bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.menu,
                      color: Color(0xFF88A63C),
                    ),
                  ),
                  const Icon(
                    Icons.notifications_none,
                    color: Color(0xFF88A63C),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              const Text(
                'Add Photo and note here',
                style: TextStyle(
                  fontSize: 18,
                  color: Color(0xFF6F8F2C),
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 20),

              /// Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF97B647),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    /// Image box
                    GestureDetector(
                      onTap: pickImage,
                      child: Container(
                        height: 160,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5EEDB),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: selectedImage == null
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(
                                    Icons.cloud_upload_outlined,
                                    size: 40,
                                    color: Color(0xFF6F8F2C),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'Upload photo',
                                    style: TextStyle(
                                      color: Color(0xFF6F8F2C),
                                    ),
                                  ),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.file(
                                  selectedImage!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    /// Note field
                    TextField(
                      controller: noteController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Add note...',
                        filled: true,
                        fillColor: const Color(0xFFF5EEDB),
                        contentPadding: const EdgeInsets.all(12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              /// Done button
              SizedBox(
                width: 120,
                child: ElevatedButton(
                  onPressed: submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF97B647),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Done'),
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}