import 'dart:io';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grad_project/features/notifications/presentation/screens/notifications_screen.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final ImagePicker picker = ImagePicker();

  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController genderController = TextEditingController();
  final TextEditingController birthDateController = TextEditingController();

  String? selectedImagePath;
  String selectedPhoneCode = '+20';
  String selectedCountryCode = 'EG';
  String selectedCountryName = 'Egypt';

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  void dispose() {
    fullNameController.dispose();
    usernameController.dispose();
    phoneController.dispose();
    genderController.dispose();
    birthDateController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      fullNameController.text = prefs.getString('profile_full_name') ?? '';
      usernameController.text = prefs.getString('profile_username') ?? '';
      phoneController.text = prefs.getString('profile_phone') ?? '';
      genderController.text = prefs.getString('profile_gender') ?? '';
      birthDateController.text = prefs.getString('profile_birth_date') ?? '';

      selectedCountryName = prefs.getString('profile_country') ?? 'Egypt';
      selectedCountryCode = prefs.getString('profile_country_code') ?? 'EG';
      selectedPhoneCode = prefs.getString('profile_phone_code') ?? '+20';

      selectedImagePath = prefs.getString('profile_image_path');
    });
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('profile_full_name', fullNameController.text.trim());
    await prefs.setString('profile_username', usernameController.text.trim());
    await prefs.setString('profile_phone', phoneController.text.trim());
    await prefs.setString('profile_gender', genderController.text.trim());
    await prefs.setString('profile_birth_date', birthDateController.text.trim());

    await prefs.setString('profile_country', selectedCountryName);
    await prefs.setString('profile_country_code', selectedCountryCode);
    await prefs.setString('profile_phone_code', selectedPhoneCode);

    if (selectedImagePath != null) {
      await prefs.setString('profile_image_path', selectedImagePath!);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile saved successfully'),
      ),
    );

    Navigator.pop(context, true);
  }

  Future<void> _pickProfileImage() async {
    final XFile? pickedImage = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedImage != null) {
      setState(() {
        selectedImagePath = pickedImage.path;
      });
    }
  }

  void _openNotifications() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const NotificationsScreen(),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      initialDate: DateTime(2000),
    );

    if (pickedDate != null) {
      setState(() {
        birthDateController.text =
            '${pickedDate.day}/${pickedDate.month}/${pickedDate.year}';
      });
    }
  }

  void _selectGender() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFFF5EEDB),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('Male'),
                onTap: () {
                  setState(() {
                    genderController.text = 'Male';
                  });
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text('Female'),
                onTap: () {
                  setState(() {
                    genderController.text = 'Female';
                  });
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInputField({
    required String hintText,
    required TextEditingController controller,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType? keyboardType,
    Widget? suffixIcon,
  }) {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: const TextStyle(
            color: Color(0xFFC9C9C9),
            fontSize: 13,
          ),
          suffixIcon: suffixIcon,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18),
          enabledBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(
              color: Color(0xFFD6D6D6),
              width: 1,
            ),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.zero,
            borderSide: BorderSide(
              color: Color(0xFF97B647),
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneField() {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color(0xFFD6D6D6),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CountryCodePicker(
            onChanged: (country) {
              setState(() {
                selectedPhoneCode = country.dialCode ?? '+20';
                selectedCountryCode = country.code ?? 'EG';
                selectedCountryName = country.name ?? 'Egypt';
              });
            },
            initialSelection: selectedCountryCode,
            favorite: const ['+20', 'EG'],
            showCountryOnly: false,
            showOnlyCountryWhenClosed: false,
            showFlag: true,
            showDropDownButton: true,
            padding: EdgeInsets.zero,
            textStyle: const TextStyle(
              color: Color(0xFF97B647),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                hintText: 'Phone',
                hintStyle: TextStyle(
                  color: Color(0xFFC9C9C9),
                  fontSize: 13,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountryField() {
    return Container(
      height: 50,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color(0xFFD6D6D6),
          width: 1,
        ),
      ),
      child: CountryCodePicker(
        onChanged: (country) {
          setState(() {
            selectedPhoneCode = country.dialCode ?? '+20';
            selectedCountryCode = country.code ?? 'EG';
            selectedCountryName = country.name ?? 'Egypt';
          });
        },
        initialSelection: selectedCountryCode,
        favorite: const ['+20', 'EG'],
        showCountryOnly: true,
        showOnlyCountryWhenClosed: true,
        showFlag: true,
        showDropDownButton: true,
        alignLeft: true,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        textStyle: const TextStyle(
          color: Color(0xFF777777),
          fontSize: 13,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5EEDB),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 12),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new,
                      color: Color(0xFF97B647),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Fill your profile',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _openNotifications,
                    icon: const Icon(
                      Icons.notifications_none,
                      color: Color(0xFF97B647),
                      size: 25,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 56,
                    backgroundColor: Colors.white,
                    backgroundImage: selectedImagePath != null
                        ? FileImage(File(selectedImagePath!))
                        : null,
                    child: selectedImagePath == null
                        ? const Icon(
                            Icons.person,
                            size: 55,
                            color: Color(0xFF97B647),
                          )
                        : null,
                  ),
                  GestureDetector(
                    onTap: _pickProfileImage,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: const Color(0xFF97B647),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: const Icon(
                        Icons.edit,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 34),
              _buildInputField(
                hintText: 'Full name',
                controller: fullNameController,
              ),
              _buildInputField(
                hintText: 'Username',
                controller: usernameController,
              ),
              _buildPhoneField(),
              _buildCountryField(),
              _buildInputField(
                hintText: 'Gender',
                controller: genderController,
                readOnly: true,
                onTap: _selectGender,
                suffixIcon: const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFFC9C9C9),
                ),
              ),
              _buildInputField(
                hintText: 'Date of Birth',
                controller: birthDateController,
                readOnly: true,
                onTap: _selectDate,
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF97B647),
                    elevation: 8,
                    shadowColor: Colors.black26,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}