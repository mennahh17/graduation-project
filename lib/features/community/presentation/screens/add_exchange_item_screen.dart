import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/core/widgets/app_notify.dart';
import 'package:grad_project/features/community/data/services/exchange_item_service.dart';

class AddExchangeItemScreen extends StatefulWidget {
  const AddExchangeItemScreen({super.key});

  @override
  State<AddExchangeItemScreen> createState() => _AddExchangeItemScreenState();
}

class _AddExchangeItemScreenState extends State<AddExchangeItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _service = ExchangeItemService();
  final _picker = ImagePicker();

  String _category = 'Seeds';
  String _condition = 'Available';
  File? _image;
  bool _isSaving = false;

  @override
  void dispose() { _nameCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }

  Future<void> _pickImage(ImageSource source) async {
    final f = await _picker.pickImage(source: source, imageQuality: 80);
    if (f != null && mounted) setState(() => _image = File(f.path));
  }

  void _showPicker() {
    showModalBottomSheet(
      context: context, backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10))),
              SizedBox(height: 14),
              Text('Add Photo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.appTextDark)),
              SizedBox(height: 14),
              Row(children: [
                Expanded(child: _PickBtn(icon: Icons.camera_alt_rounded, label: 'Camera',
                    onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); })),
                SizedBox(width: 12),
                Expanded(child: _PickBtn(icon: Icons.photo_library_rounded, label: 'Gallery',
                    onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); })),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      await _service.addExchangeItem(
        itemName: _nameCtrl.text.trim(),
        category: _category,
        description: _descCtrl.text.trim(),
        condition: _condition,
        imageFile: _image,
      );
      if (mounted) {
        AppNotify.success(context, 'Item posted to the exchange market! 🌱', title: 'Posted!');
        await Future.delayed(const Duration(milliseconds: 700));
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) AppNotify.error(context, 'Failed to post item', title: 'Error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).viewPadding.top + 14, 20, 22),
            decoration: const BoxDecoration(
              gradient: kMainGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Row(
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Add Exchange Item', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('Share with the community', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image picker
                    GestureDetector(
                      onTap: _showPicker,
                      child: Container(
                        height: 180,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: _image == null ? kLightGreen : null,
                          borderRadius: BorderRadius.circular(18),
                          border: _image == null ? Border.all(color: kMedGreen, width: 1.5) : null,
                          boxShadow: _image != null ? [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)] : null,
                        ),
                        child: _image == null
                            ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Container(padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(color: kMedGreen.withValues(alpha: 0.2), shape: BoxShape.circle),
                                    child: Icon(Icons.add_photo_alternate_outlined, size: 36, color: kDarkGreen)),
                                SizedBox(height: 10),
                                Text('Tap to add photo', style: TextStyle(color: kDarkGreen, fontWeight: FontWeight.w600)),
                                Text('Optional', style: TextStyle(color: context.appTextGrey, fontSize: 12)),
                              ])
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(18),
                                child: Stack(fit: StackFit.expand, children: [
                                  Image.file(_image!, fit: BoxFit.cover),
                                  Positioned(top: 8, right: 8,
                                      child: GestureDetector(
                                        onTap: () => setState(() => _image = null),
                                        child: Container(padding: const EdgeInsets.all(4),
                                            decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                                            child: Icon(Icons.close_rounded, color: Colors.white, size: 16)),
                                      )),
                                ]),
                              ),
                      ),
                    ),
                    SizedBox(height: 20),

                    _label('Item Name'),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _nameCtrl,
                      style: TextStyle(fontSize: 14, color: context.appTextDark),
                      decoration: kInputDecoration('e.g. Tomato Seeds', icon: Icons.eco_outlined),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter item name' : null,
                    ),
                    SizedBox(height: 16),

                    _label('Category'),
                    SizedBox(height: 8),
                    _DropdownField(
                      value: _category,
                      items: const ['Seeds', 'Tools', 'Plant'],
                      onChanged: (v) => setState(() => _category = v!),
                      icon: Icons.category_outlined,
                    ),
                    SizedBox(height: 16),

                    _label('Status'),
                    SizedBox(height: 8),
                    _DropdownField(
                      value: _condition,
                      items: const ['Available', 'Reserved'],
                      onChanged: (v) => setState(() => _condition = v!),
                      icon: Icons.info_outline_rounded,
                    ),
                    SizedBox(height: 16),

                    _label('Description'),
                    SizedBox(height: 8),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 4,
                      style: TextStyle(fontSize: 14, color: context.appTextDark),
                      decoration: kInputDecoration('Describe your item...', icon: Icons.description_outlined),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter description' : null,
                    ),
                    SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _save,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kDarkGreen, foregroundColor: Colors.white, elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                        child: _isSaving
                            ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Icon(Icons.swap_horiz_rounded, size: 20),
                                SizedBox(width: 8),
                                Text('Post Item', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                              ]),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) => Text(text, style: TextStyle(fontWeight: FontWeight.w700, color: context.appTextDark, fontSize: 14));
}

class _DropdownField extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final IconData icon;
  const _DropdownField({required this.value, required this.items, required this.onChanged, required this.icon});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: context.appTextGrey, size: 20),
        filled: true, fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kLightGreen, width: 1.2)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kMedGreen, width: 1.5)),
      ),
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(color: context.appTextDark, fontSize: 14)))).toList(),
    );
  }
}

class _PickBtn extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  const _PickBtn({required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(14)),
        child: Column(children: [
          Icon(icon, color: kDarkGreen, size: 26),
          SizedBox(height: 6),
          Text(label, style: TextStyle(color: kDarkGreen, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}
