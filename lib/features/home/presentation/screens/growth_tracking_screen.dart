import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:grad_project/core/theme/app_theme.dart';

import '../../data/models/growth_tracking_item_model.dart';
import '../../data/models/plant_model.dart';
import '../../data/services/growth_tracking_service.dart';

class GrowthTrackingScreen extends StatefulWidget {
  final PlantModel plant;
  const GrowthTrackingScreen({super.key, required this.plant});

  @override
  State<GrowthTrackingScreen> createState() => _GrowthTrackingScreenState();
}

class _GrowthTrackingScreenState extends State<GrowthTrackingScreen>
    with SingleTickerProviderStateMixin {
  final _noteCtrl = TextEditingController();
  final _service = GrowthTrackingService();
  final _picker = ImagePicker();

  File? _selectedImage;
  bool _isSaving = false;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    _fadeCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickImage(ImageSource source) async {
    final f = await _picker.pickImage(source: source, imageQuality: 85);
    if (f != null && mounted) setState(() => _selectedImage = File(f.path));
  }

  void _showPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 16),
              Text('Add Photo',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.appTextDark)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _PickerBtn(
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.camera);
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PickerBtn(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      onTap: () {
                        Navigator.pop(context);
                        _pickImage(ImageSource.gallery);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_selectedImage == null) {
      _snack('Please add a photo first 📸', kWarning);
      return;
    }
    if (_noteCtrl.text.trim().isEmpty) {
      _snack('Please add a note about the growth', kWarning);
      return;
    }
    setState(() => _isSaving = true);
    try {
      await _service.addGrowthUpdate(
        plantId: widget.plant.id,
        imageFile: _selectedImage!,
        note: _noteCtrl.text.trim(),
      );
      _noteCtrl.clear();
      setState(() => _selectedImage = null);
      _snack('Growth update saved! 🌱', kMedGreen);
    } catch (e) {
      _snack('Failed to save: $e', kDanger);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: const TextStyle(color: Colors.white)),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: FadeTransition(
        opacity: _fade,
        child: CustomScrollView(
          slivers: [
            // ── App bar ─────────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              backgroundColor: kDarkGreen,
              iconTheme: const IconThemeData(color: Colors.white),
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  '${widget.plant.name} Growth',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold),
                ),
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [kDarkGreen, kMedGreen],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                          right: -10,
                          bottom: -10,
                          child: Icon(Icons.timeline_rounded,
                              size: 130,
                              color: Colors.white.withOpacity(0.10))),
                      Positioned(
                          left: 16,
                          bottom: 56,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(12)),
                                child: const Icon(Icons.local_florist_outlined,
                                    color: Colors.white, size: 24),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Track every step of growth 🌱',
                                style: TextStyle(
                                    color: Colors.white.withOpacity(0.85),
                                    fontSize: 12),
                              ),
                            ],
                          )),
                    ],
                  ),
                ),
              ),
            ),

            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Add update section ─────────────────────────────
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: context.appCard,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.07),
                              blurRadius: 12,
                              offset: const Offset(0, 4))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                    color: kLightGreen,
                                    borderRadius: BorderRadius.circular(10)),
                                child: const Icon(Icons.add_photo_alternate_outlined,
                                    color: kDarkGreen, size: 18),
                              ),
                              const SizedBox(width: 10),
                              Text('Add Growth Update',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: context.appTextDark)),
                            ],
                          ),
                          const SizedBox(height: 14),

                          // Image picker
                          GestureDetector(
                            onTap: _showPicker,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              width: double.infinity,
                              height: 200,
                              decoration: BoxDecoration(
                                color: context.appLightGreen,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: _selectedImage != null
                                      ? kMedGreen
                                      : kMedGreen.withOpacity(0.4),
                                  width: _selectedImage != null ? 2 : 1,
                                ),
                              ),
                              child: _selectedImage == null
                                  ? Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(14),
                                          decoration: BoxDecoration(
                                              color:
                                                  kMedGreen.withOpacity(0.2),
                                              shape: BoxShape.circle),
                                          child: const Icon(
                                              Icons.add_a_photo_rounded,
                                              color: kDarkGreen,
                                              size: 36),
                                        ),
                                        const SizedBox(height: 10),
                                        Text('Tap to add growth photo',
                                            style: TextStyle(
                                                color: context.appTextDark,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14)),
                                        const SizedBox(height: 4),
                                        Text('Camera or Gallery',
                                            style: TextStyle(
                                                color: context.appTextGrey,
                                                fontSize: 12)),
                                      ],
                                    )
                                  : Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(18),
                                          child: Image.file(_selectedImage!,
                                              width: double.infinity,
                                              height: 200,
                                              fit: BoxFit.cover),
                                        ),
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: GestureDetector(
                                            onTap: () => setState(
                                                () => _selectedImage = null),
                                            child: Container(
                                              padding: const EdgeInsets.all(6),
                                              decoration: const BoxDecoration(
                                                  color: Colors.black54,
                                                  shape: BoxShape.circle),
                                              child: const Icon(
                                                  Icons.close_rounded,
                                                  color: Colors.white,
                                                  size: 16),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 8,
                                          right: 8,
                                          child: GestureDetector(
                                            onTap: _showPicker,
                                            child: Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                  color: Colors.white
                                                      .withOpacity(0.9),
                                                  shape: BoxShape.circle),
                                              child: const Icon(
                                                  Icons.edit_rounded,
                                                  color: kDarkGreen,
                                                  size: 16),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Note field
                          TextField(
                            controller: _noteCtrl,
                            maxLines: 3,
                            style: TextStyle(
                                color: context.appTextDark, fontSize: 14),
                            decoration: InputDecoration(
                              hintText:
                                  'Describe the growth... (e.g. new leaves appeared)',
                              hintStyle: TextStyle(
                                  color: context.appTextGrey, fontSize: 13),
                              filled: true,
                              fillColor: context.appLightGreen,
                              contentPadding: const EdgeInsets.all(14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide(
                                    color: kMedGreen.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: const BorderSide(
                                    color: kMedGreen, width: 1.5),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),

                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isSaving ? null : _save,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kDarkGreen,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16)),
                              ),
                              child: _isSaving
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: Colors.white),
                                    )
                                  : const Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.save_rounded, size: 18),
                                        SizedBox(width: 8),
                                        Text('Save Update',
                                            style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700)),
                                      ],
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Timeline ─────────────────────────────────────
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                              color: kLightGreen,
                              borderRadius: BorderRadius.circular(10)),
                          child: const Icon(Icons.timeline_rounded,
                              color: kDarkGreen, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Text('Growth Timeline',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: context.appTextDark)),
                      ],
                    ),
                    const SizedBox(height: 14),

                    StreamBuilder<List<GrowthTrackingItemModel>>(
                      stream:
                          _service.getGrowthUpdatesStream(widget.plant.id),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: Padding(
                            padding: EdgeInsets.all(32),
                            child: CircularProgressIndicator(color: kMedGreen),
                          ));
                        }

                        if (snapshot.hasError) {
                          return Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                color: context.appCard,
                                borderRadius: BorderRadius.circular(16)),
                            child: Text(
                              'Error: ${snapshot.error}',
                              style: const TextStyle(color: kDanger),
                            ),
                          );
                        }

                        final items = snapshot.data ?? [];
                        if (items.isEmpty) {
                          return Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: context.appLightGreen,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.local_florist_outlined,
                                    color: kMedGreen, size: 40),
                                const SizedBox(height: 10),
                                Text('No growth updates yet',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: kDarkGreen,
                                        fontSize: 15)),
                                const SizedBox(height: 4),
                                Text(
                                    'Add your first update to track the plant\'s progress',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        color: kMedGreen, fontSize: 12)),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: items.asMap().entries.map((entry) {
                            final i = entry.key;
                            final item = entry.value;
                            return _TimelineItem(
                              item: item,
                              isFirst: i == 0,
                              isLast: i == items.length - 1,
                              formatDate: _formatDate,
                              onDelete: () =>
                                  _service.deleteGrowthUpdate(item.id),
                            );
                          }).toList(),
                        );
                      },
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _PickerBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
              color: kLightGreen, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              Icon(icon, color: kDarkGreen, size: 28),
              const SizedBox(height: 6),
              Text(label,
                  style: const TextStyle(
                      color: kDarkGreen, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}

class _TimelineItem extends StatelessWidget {
  final GrowthTrackingItemModel item;
  final bool isFirst;
  final bool isLast;
  final String Function(DateTime) formatDate;
  final VoidCallback onDelete;

  const _TimelineItem({
    required this.item,
    required this.isFirst,
    required this.isLast,
    required this.formatDate,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: isFirst ? kDarkGreen : kMedGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: [
                      BoxShadow(
                          color: kMedGreen.withOpacity(0.3), blurRadius: 4)
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                        width: 2,
                        color: kLightGreen,
                        margin: const EdgeInsets.symmetric(vertical: 2)),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Content
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.appCard,
                borderRadius: BorderRadius.circular(18),
                border: isFirst
                    ? Border.all(color: kMedGreen.withOpacity(0.4))
                    : null,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 3))
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: isFirst ? kDarkGreen : kLightGreen,
                            borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          formatDate(item.createdAt),
                          style: TextStyle(
                              color: isFirst ? Colors.white : kDarkGreen,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      if (isFirst) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                              color: kMedGreen.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(8)),
                          child: const Text('Latest',
                              style: TextStyle(
                                  color: kMedGreen,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                      const Spacer(),
                      GestureDetector(
                        onTap: onDelete,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                              color: kDanger.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.delete_outline_rounded,
                              color: kDanger, size: 16),
                        ),
                      ),
                    ],
                  ),
                  if (item.imageUrl.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CachedNetworkImage(
                        imageUrl: item.imageUrl,
                        width: double.infinity,
                        height: 160,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                            height: 160,
                            color: kLightGreen,
                            child: const Center(
                                child: CircularProgressIndicator(
                                    color: kMedGreen))),
                        errorWidget: (_, __, ___) => Container(
                            height: 80,
                            color: kLightGreen,
                            child: const Center(
                                child: Icon(Icons.image_not_supported_outlined,
                                    color: kMedGreen))),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(item.note,
                      style: TextStyle(
                          color: context.appTextDark,
                          fontSize: 13,
                          height: 1.5)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
