import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/home/data/services/plant_classifier.dart';
import 'package:grad_project/features/home/presentation/screens/diagnosis_loading_screen.dart';
import 'package:grad_project/features/home/presentation/screens/diagnosis_result_screen.dart';
import 'package:grad_project/features/notifications/data/services/notification_service.dart';

class AddPlantScreen extends StatefulWidget {
  final String? plantId;
  final String? initialPlantName;

  const AddPlantScreen({super.key, this.plantId, this.initialPlantName});

  @override
  State<AddPlantScreen> createState() => _AddPlantScreenState();
}

class _AddPlantScreenState extends State<AddPlantScreen> {
  final ImagePicker _picker = ImagePicker();
  final PlantClassifier _classifier = PlantClassifier();
  final TextEditingController _noteController = TextEditingController();

  File? _selectedImage;
  String _selectedPlant = 'tomato';

  static const _plantOptions = [
    {'emoji': '🍎', 'label': 'Apple',   'value': 'apple'},
    {'emoji': '🥔', 'label': 'Potato',  'value': 'potato'},
    {'emoji': '🍅', 'label': 'Tomato',  'value': 'tomato'},
  ];

  @override
  void initState() {
    super.initState();
    final initial = (widget.initialPlantName ?? '').toLowerCase();
    if (initial.contains('potato')) _selectedPlant = 'potato';
    else if (initial.contains('tomato')) _selectedPlant = 'tomato';
    else _selectedPlant = 'apple';
  }

  @override
  void dispose() {
    _noteController.dispose();
    _classifier.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? f = await _picker.pickImage(source: source, imageQuality: 85);
      if (f != null) setState(() => _selectedImage = File(f.path));
    } catch (_) {}
  }

  void _showPicker() {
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
              Text('Choose Image Source', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: context.appTextDark)),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _PickerOption(icon: Icons.camera_alt_rounded, label: 'Camera',
                      onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); })),
                  SizedBox(width: 12),
                  Expanded(child: _PickerOption(icon: Icons.photo_library_rounded, label: 'Gallery',
                      onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); })),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _diagnose() async {
    if (_selectedImage == null) {
      _showSnack('Please add a plant photo first');
      return;
    }

    final opt = _plantOptions.firstWhere((p) => p['value'] == _selectedPlant);
    final plantName = '${opt['emoji']} ${opt['label']}';

    // Push the creative loading screen and await result
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => DiagnosisLoadingScreen(
          diagnosisFuture: Future.microtask(() => _classifier.classify(_selectedImage!, plantName: _selectedPlant)),
          plantName: plantName,
          imagePath: _selectedImage!.path,
        ),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );

    if (!mounted) return;
    if (result == null || result.containsKey('error')) {
      _showSnack(result?['error'] ?? 'Diagnosis failed');
      return;
    }

    // ── Plant mismatch: show blocking dialog and abort ────────────────────────
    if (result.containsKey('warning')) {
      await _showWrongPlantDialog(result['warning'] as String);
      return;
    }

    final disease = result['disease'] as String;
    if (!disease.toLowerCase().contains('healthy') &&
        !disease.toLowerCase().contains('uncertain')) {
      NotificationService().addDiseaseAlert(plantName, disease);
    }

    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => DiagnosisResultScreen(
        plantId: widget.plantId,
        imagePath: _selectedImage!.path,
        plantName: plantName,
        diseaseName: disease,
        confidence: (result['confidence'] as double) / 100,
        status: result['status'],
        note: _noteController.text.trim().isNotEmpty
            ? _noteController.text.trim()
            : result['recommendation'] ?? '',
      ),
    ));
  }

  Future<void> _showWrongPlantDialog(String warningDetail) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon container
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: kWarning.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.swap_horiz_rounded, color: kWarning, size: 36),
              ),
              const SizedBox(height: 16),
              const Text(
                'Wrong Plant Selected',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'The uploaded image does not appear to belong to the selected plant. '
                'Please choose the correct plant type and try again.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, height: 1.55),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: kWarning.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kWarning.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline_rounded, color: kWarning, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        warningDetail,
                        style: const TextStyle(fontSize: 12, color: kWarning, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kDarkGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Select Correct Plant',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: kDarkGreen));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // ── Gradient Header ───────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [kDarkGreen, kMedGreen],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Stack(
              children: [
                Positioned(right: -10, top: -10,
                  child: Icon(Icons.biotech_outlined, size: 110,
                      color: Colors.white.withOpacity(0.10))),
                Positioned(left: -20, bottom: -10,
                  child: Icon(Icons.eco_rounded, size: 90,
                      color: Colors.white.withOpacity(0.08))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(Icons.biotech_outlined, color: Colors.white, size: 32),
                    ),
                    SizedBox(height: 12),
                    Text('AI Diagnosis 🔬',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 4),
                    Text('Take a photo of a leaf to detect disease',
                        style: TextStyle(fontSize: 13, color: Colors.white.withOpacity(0.85))),
                  ],
                ),
              ],
            ),
          ),

          // ── Scrollable content ────────────────────────────────────────────
          Expanded(
            child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 8),

              // ── Image picker ──────────────────────────────────────────────
              GestureDetector(
                onTap: _showPicker,
                child: Container(
                  width: double.infinity,
                  height: 230,
                  decoration: BoxDecoration(
                    color: _selectedImage == null ? kLightGreen : null,
                    borderRadius: BorderRadius.circular(24),
                    border: _selectedImage == null
                        ? Border.all(color: kMedGreen, width: 1.5, style: BorderStyle.solid)
                        : null,
                    boxShadow: _selectedImage != null
                        ? [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 12, offset: const Offset(0, 4))]
                        : null,
                  ),
                  child: _selectedImage == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(color: kMedGreen.withOpacity(0.2), shape: BoxShape.circle),
                              child: Icon(Icons.add_a_photo_rounded, color: kDarkGreen, size: 42),
                            ),
                            SizedBox(height: 12),
                            Text('Tap to add plant photo',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kDarkGreen)),
                            SizedBox(height: 4),
                            Text('Camera or Gallery', style: TextStyle(fontSize: 12, color: context.appTextGrey)),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(_selectedImage!, fit: BoxFit.cover),
                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: GestureDetector(
                                  onTap: _showPicker,
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle),
                                    child: Icon(Icons.edit_rounded, color: kDarkGreen, size: 18),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),

              SizedBox(height: 24),

              // ── Plant type selector ────────────────────────────────────────
              Text('Plant Type', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.appTextDark)),
              SizedBox(height: 10),
              Row(
                children: _plantOptions.map((opt) {
                  final isSelected = opt['value'] == _selectedPlant;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedPlant = opt['value']!),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? kDarkGreen : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? kDarkGreen : kLightGreen,
                              width: isSelected ? 2 : 1,
                            ),
                            boxShadow: isSelected
                                ? [BoxShadow(color: kDarkGreen.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))]
                                : null,
                          ),
                          child: Column(
                            children: [
                              Text(opt['emoji']!, style: TextStyle(fontSize: 24)),
                              SizedBox(height: 4),
                              Text(opt['label']!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? Colors.white : kTextDark,
                                  )),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              SizedBox(height: 22),

              // ── Note ──────────────────────────────────────────────────────
              Text('Note (optional)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.appTextDark)),
              SizedBox(height: 10),
              TextField(
                controller: _noteController,
                maxLines: 3,
                decoration: kInputDecoration('Any symptoms you noticed...', icon: Icons.edit_note_rounded),
              ),

              SizedBox(height: 28),

              // ── Diagnose button ───────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _diagnose,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kDarkGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.biotech_outlined, size: 20),
                      SizedBox(width: 8),
                      Text('Diagnose Plant', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 12),

              // ── Photo tips card ────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: kLightGreen,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: kMedGreen.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                              color: kDarkGreen.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(8)),
                          child: Icon(Icons.tips_and_updates_rounded,
                              color: kDarkGreen, size: 16),
                        ),
                        SizedBox(width: 8),
                        Text('For Best Accuracy',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: kDarkGreen,
                                fontSize: 13)),
                      ],
                    ),
                    SizedBox(height: 10),
                    _TipRow(icon: Icons.crop_free_rounded,
                        text: 'Fill the frame with ONE leaf — 15–20 cm away'),
                    _TipRow(icon: Icons.wb_sunny_outlined,
                        text: 'Natural daylight only — no shadows or flash'),
                    _TipRow(icon: Icons.blur_off_rounded,
                        text: 'Keep the photo sharp and in focus'),
                    _TipRow(icon: Icons.gradient_rounded,
                        text: 'Plain background = much better accuracy'),
                    _TipRow(
                        icon: Icons.warning_amber_rounded,
                        text: 'Avoid Google images — they give inaccurate results',
                        isWarning: true),
                  ],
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
}

class _TipRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isWarning;
  const _TipRow({required this.icon, required this.text, this.isWarning = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon,
                color: isWarning ? kWarning : kDarkGreen,
                size: 15),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 12,
                      color: isWarning ? kWarning : kDarkGreen,
                      height: 1.4,
                      fontWeight: isWarning ? FontWeight.w600 : FontWeight.normal)),
            ),
          ],
        ),
      );
}

class _PickerOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _PickerOption({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Icon(icon, color: kDarkGreen, size: 28),
            SizedBox(height: 6),
            Text(label, style: TextStyle(color: kDarkGreen, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
