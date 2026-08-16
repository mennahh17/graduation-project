import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/core/widgets/app_notify.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _picker = ImagePicker();
  final _fullNameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _genderCtrl = TextEditingController();
  final _birthDateCtrl = TextEditingController();

  String? _imagePath;
  String _phoneCode = '+20';
  String _countryCode = 'EG';
  String _countryName = 'Egypt';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _usernameCtrl.dispose();
    _phoneCtrl.dispose();
    _genderCtrl.dispose();
    _birthDateCtrl.dispose();
    super.dispose();
  }

  // Keys are prefixed with UID so each account has separate data
  String _key(String k) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'guest';
    return '${uid}_$k';
  }

  Future<void> _loadData() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      _fullNameCtrl.text = p.getString(_key('profile_full_name')) ?? '';
      _usernameCtrl.text = p.getString(_key('profile_username')) ?? '';
      _phoneCtrl.text = p.getString(_key('profile_phone')) ?? '';
      _genderCtrl.text = p.getString(_key('profile_gender')) ?? '';
      _birthDateCtrl.text = p.getString(_key('profile_birth_date')) ?? '';
      _countryName = p.getString(_key('profile_country')) ?? 'Egypt';
      _countryCode = p.getString(_key('profile_country_code')) ?? 'EG';
      _phoneCode = p.getString(_key('profile_phone_code')) ?? '+20';
      _imagePath = p.getString(_key('profile_image_path'));
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final p = await SharedPreferences.getInstance();
    await p.setString(_key('profile_full_name'), _fullNameCtrl.text.trim());
    await p.setString(_key('profile_username'), _usernameCtrl.text.trim());
    await p.setString(_key('profile_phone'), _phoneCtrl.text.trim());
    await p.setString(_key('profile_gender'), _genderCtrl.text.trim());
    await p.setString(_key('profile_birth_date'), _birthDateCtrl.text.trim());
    await p.setString(_key('profile_country'), _countryName);
    await p.setString(_key('profile_country_code'), _countryCode);
    await p.setString(_key('profile_phone_code'), _phoneCode);
    if (_imagePath != null) await p.setString(_key('profile_image_path'), _imagePath!);
    // Also sync full_name to Firestore so search stays up-to-date
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'full_name': _fullNameCtrl.text.trim(),
          'updated_at': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    } catch (_) {}

    if (mounted) {
      setState(() => _saving = false);
      AppNotify.success(context, 'Profile updated successfully!', title: 'Saved ✓');
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) Navigator.pop(context, true);
    }
  }

  Future<void> _pickImage() async {
    final f = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (f != null && mounted) setState(() => _imagePath = f.path);
  }

  void _selectGender() {
    showModalBottomSheet(
      context: context, backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
            SizedBox(height: 16),
            Text('Select Gender', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.appTextDark)),
            SizedBox(height: 12),
            _GenderTile(label: 'Male', icon: Icons.male_rounded, selected: _genderCtrl.text == 'Male',
                onTap: () { setState(() => _genderCtrl.text = 'Male'); Navigator.pop(context); }),
            SizedBox(height: 8),
            _GenderTile(label: 'Female', icon: Icons.female_rounded, selected: _genderCtrl.text == 'Female',
                onTap: () { setState(() => _genderCtrl.text = 'Female'); Navigator.pop(context); }),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final dt = await showDatePicker(
      context: context,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      initialDate: DateTime(2000),
      builder: (_, child) => Theme(
        data: ThemeData.light().copyWith(colorScheme: const ColorScheme.light(primary: kDarkGreen)),
        child: child!,
      ),
    );
    if (dt != null) setState(() => _birthDateCtrl.text = '${dt.day}/${dt.month}/${dt.year}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // ── Header with avatar ─────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).viewPadding.top + 14, 20, 30),
            decoration: const BoxDecoration(
              gradient: kMainGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Stack(
              children: [
                Positioned(right: -20, top: -10,
                    child: Icon(Icons.person_rounded, size: 160, color: Colors.white.withValues(alpha: 0.07))),
                Column(
                  children: [
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
                            child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                          ),
                        ),
                        SizedBox(width: 14),
                        Text('Edit Profile', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 24),
                    // Avatar
                    GestureDetector(
                      onTap: _pickImage,
                      child: Stack(
                        children: [
                          Container(
                            width: 100, height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                            child: ClipOval(
                              child: _imagePath != null
                                  ? Image.file(File(_imagePath!), fit: BoxFit.cover)
                                  : Icon(Icons.person_rounded, size: 60, color: Colors.white),
                            ),
                          ),
                          Positioned(
                            bottom: 2, right: 2,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: Icon(Icons.camera_alt_rounded, size: 16, color: kDarkGreen),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10),
                    Text('Tap to change photo', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),

          // ── Form ──────────────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Full Name'),
                  SizedBox(height: 8),
                  _field(_fullNameCtrl, 'Enter your full name', icon: Icons.person_outline_rounded),
                  SizedBox(height: 16),

                  _label('Username'),
                  SizedBox(height: 8),
                  _field(_usernameCtrl, '@username', icon: Icons.alternate_email_rounded),
                  SizedBox(height: 16),

                  _label('Phone Number'),
                  SizedBox(height: 8),
                  _phoneField(),
                  SizedBox(height: 16),

                  _label('Country'),
                  SizedBox(height: 8),
                  _countryField(),
                  SizedBox(height: 16),

                  _label('Gender'),
                  SizedBox(height: 8),
                  GestureDetector(
                    onTap: _selectGender,
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kLightGreen, width: 1.2),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.wc_rounded, color: context.appTextGrey, size: 20),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _genderCtrl.text.isEmpty ? 'Select gender' : _genderCtrl.text,
                              style: TextStyle(
                                color: _genderCtrl.text.isEmpty ? kTextGrey : kTextDark,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Icon(Icons.keyboard_arrow_down_rounded, color: context.appTextGrey),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),

                  _label('Date of Birth'),
                  SizedBox(height: 8),
                  GestureDetector(
                    onTap: _selectDate,
                    child: Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kLightGreen, width: 1.2),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.cake_outlined, color: context.appTextGrey, size: 20),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _birthDateCtrl.text.isEmpty ? 'Select date of birth' : _birthDateCtrl.text,
                              style: TextStyle(
                                color: _birthDateCtrl.text.isEmpty ? kTextGrey : kTextDark,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          Icon(Icons.calendar_today_outlined, color: context.appTextGrey, size: 18),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 28),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kDarkGreen, foregroundColor: Colors.white, elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      child: _saving
                          ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                          : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Icon(Icons.check_rounded, size: 20),
                              SizedBox(width: 8),
                              Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            ]),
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

  Widget _label(String text) => Text(text, style: TextStyle(fontWeight: FontWeight.w700, color: context.appTextDark, fontSize: 14));

  Widget _field(TextEditingController ctrl, String hint, {IconData? icon}) {
    return TextField(
      controller: ctrl,
      style: TextStyle(fontSize: 14, color: context.appTextDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: context.appTextGrey, fontSize: 14),
        prefixIcon: icon != null ? Icon(icon, color: context.appTextGrey, size: 20) : null,
        filled: true, fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kLightGreen, width: 1.2)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kMedGreen, width: 1.5)),
      ),
    );
  }

  Widget _phoneField() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kLightGreen, width: 1.2),
      ),
      child: Row(
        children: [
          CountryCodePicker(
            onChanged: (c) => setState(() { _phoneCode = c.dialCode ?? '+20'; _countryCode = c.code ?? 'EG'; }),
            initialSelection: _countryCode,
            favorite: const ['+20', 'EG'],
            showFlag: true,
            showDropDownButton: true,
            padding: EdgeInsets.zero,
            textStyle: TextStyle(color: kDarkGreen, fontSize: 13, fontWeight: FontWeight.w600),
          ),
          Container(width: 1, height: 24, color: kLightGreen),
          Expanded(
            child: TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              style: TextStyle(fontSize: 14, color: context.appTextDark),
              decoration: InputDecoration(
                hintText: 'Phone number',
                hintStyle: TextStyle(color: context.appTextGrey, fontSize: 14),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _countryField() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kLightGreen, width: 1.2),
      ),
      child: CountryCodePicker(
        onChanged: (c) => setState(() { _countryCode = c.code ?? 'EG'; _countryName = c.name ?? 'Egypt'; }),
        initialSelection: _countryCode,
        favorite: const ['+20', 'EG'],
        showCountryOnly: true,
        showOnlyCountryWhenClosed: true,
        showFlag: true,
        showDropDownButton: true,
        alignLeft: true,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        textStyle: TextStyle(color: context.appTextDark, fontSize: 14),
      ),
    );
  }
}

class _GenderTile extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _GenderTile({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? kLightGreen : kBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? kMedGreen : Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? kDarkGreen : kTextGrey, size: 22),
            SizedBox(width: 12),
            Text(label, style: TextStyle(fontWeight: FontWeight.w600, color: selected ? kDarkGreen : kTextDark, fontSize: 15)),
            Spacer(),
            if (selected) Icon(Icons.check_circle_rounded, color: kDarkGreen, size: 20),
          ],
        ),
      ),
    );
  }
}
