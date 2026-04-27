import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grad_project/features/community/data/models/exchange_item_model.dart';

class AddExchangeItemScreen extends StatefulWidget {
  const AddExchangeItemScreen({super.key});

  @override
  State<AddExchangeItemScreen> createState() => _AddExchangeItemScreenState();
}

class _AddExchangeItemScreenState extends State<AddExchangeItemScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController itemNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  String selectedCategory = 'Seeds';
  String selectedCondition = 'Available';

  File? selectedImage;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        selectedImage = File(pickedFile.path);
      });
    }
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      final newItem = ExchangeItemModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        itemName: itemNameController.text.trim(),
        category: selectedCategory,
        description: descriptionController.text.trim(),
        condition: selectedCondition,
        ownerName: 'You',
        datePosted: DateTime.now(),
      );

      Navigator.pop(context, newItem);
    }
  }

  @override
  void dispose() {
    itemNameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      appBar: AppBar(
        backgroundColor: const Color(0xFF97B647),
        elevation: 0,
        title: const Text(
          'Add Exchange Item',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// 🔥 IMAGE PICKER
              GestureDetector(
                onTap: _showImagePicker,
                child: Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: selectedImage == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo,
                                size: 40, color: Color(0xFF88A63C)),
                            SizedBox(height: 8),
                            Text(
                              'Add item photo',
                              style: TextStyle(
                                color: Color(0xFF6F8F2C),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.file(
                            selectedImage!,
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 16),

              _buildTextField(
                controller: itemNameController,
                label: 'Item name',
                icon: Icons.eco,
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: _inputDecoration('Category', Icons.category),
                items: const [
                  DropdownMenuItem(value: 'Seeds', child: Text('Seeds')),
                  DropdownMenuItem(value: 'Tools', child: Text('Tools')),
                  DropdownMenuItem(value: 'Plant', child: Text('Plant')),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: selectedCondition,
                decoration: _inputDecoration('Status', Icons.info_outline),
                items: const [
                  DropdownMenuItem(value: 'Available', child: Text('Available')),
                  DropdownMenuItem(value: 'Reserved', child: Text('Reserved')),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedCondition = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter description';
                  }
                  return null;
                },
                decoration:
                    _inputDecoration('Description', Icons.description),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _saveItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF97B647),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text(
                    'Post Item',
                    style: TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter $label';
        }
        return null;
      },
      decoration: _inputDecoration(label, icon),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF88A63C)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
    );
  }
}