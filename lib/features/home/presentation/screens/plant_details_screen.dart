import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/features/home/presentation/screens/add_plant_screen.dart';

import '../../data/services/plant_service.dart';
import '../../data/services/diagnosis_service.dart';
import '../../data/models/diagnosis_history_item_model.dart';
import '../../data/models/plant_model.dart';

import 'growth_tracking_screen.dart';
import 'diagnosis_result_screen.dart';

class PlantDetailsScreen extends StatefulWidget {
  final PlantModel plant;

  const PlantDetailsScreen({
    super.key,
    required this.plant,
  });

  @override
  State<PlantDetailsScreen> createState() => _PlantDetailsScreenState();
}

class _PlantDetailsScreenState extends State<PlantDetailsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _headerCtrl;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;

  @override
  void initState() {
    super.initState();
    _headerCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _headerFade = CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut);
    _headerSlide = Tween<Offset>(
            begin: const Offset(0, 0.12), end: Offset.zero)
        .animate(CurvedAnimation(parent: _headerCtrl, curve: Curves.easeOut));
    _headerCtrl.forward();
  }

  @override
  void dispose() {
    _headerCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'just now';
  }

  Widget _plantImage() {
    if (widget.plant.imageUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: widget.plant.imageUrl,
        width: double.infinity, height: 260,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) => _imgFallback(),
      );
    }
    if (widget.plant.imagePath.startsWith('assets/')) {
      return Image.asset(widget.plant.imagePath,
          width: double.infinity, height: 260, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _imgFallback());
    }
    if (widget.plant.imagePath.isNotEmpty) {
      return Image.file(File(widget.plant.imagePath),
          width: double.infinity, height: 260, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _imgFallback());
    }
    return _imgFallback();
  }

  Widget _imgFallback() => Container(
        width: double.infinity, height: 260,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kDarkGreen, kMedGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_florist_rounded,
                size: 70, color: Colors.white.withOpacity(0.6)),
            SizedBox(height: 8),
            Text(widget.plant.name,
                style: TextStyle(
                    color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600)),
          ],
        ),
      );

  Future<void> _confirmDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Plant', style: TextStyle(color: context.appTextDark)),
        content: Text(
          'Are you sure you want to delete ${widget.plant.name}?',
          style: TextStyle(color: context.appTextGrey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: context.appTextGrey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: kDanger,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            child: Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await PlantService().deletePlant(widget.plant.id);
        if (mounted) Navigator.pop(context);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete plant.')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // ── Hero header ──────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Stack(
              children: [
                SizedBox(
                  height: 260,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(bottom: Radius.circular(32)),
                    child: _plantImage(),
                  ),
                ),
                // Gradient overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius:
                          const BorderRadius.vertical(bottom: Radius.circular(32)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.45),
                          Colors.transparent,
                          Colors.black.withOpacity(0.55),
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),
                // Back + delete buttons
                Positioned(
                  top: MediaQuery.of(context).viewPadding.top + 12,
                  left: 16,
                  right: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _HeroBtn(
                        icon: Icons.arrow_back_ios_new,
                        onTap: () => Navigator.pop(context),
                      ),
                      _HeroBtn(
                        icon: Icons.delete_outline_rounded,
                        onTap: _confirmDelete,
                      ),
                    ],
                  ),
                ),
                // Plant name + health badge
                Positioned(
                  bottom: 18, left: 18, right: 18,
                  child: FadeTransition(
                    opacity: _headerFade,
                    child: SlideTransition(
                      position: _headerSlide,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.plant.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              shadows: [Shadow(blurRadius: 8, color: Colors.black54)],
                            ),
                          ),
                          SizedBox(height: 6),
                          Row(
                            children: [
                              _HealthBadge(status: widget.plant.healthStatus),
                              SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.22),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Planted ${_formatDate(widget.plant.plantedAt)}',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Care status cards ──────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _CareStatusCard(
                          icon: Icons.water_drop_rounded,
                          label: 'Water',
                          color: const Color(0xFF3A9EDD),
                          bg: const Color(0xFFE3F4FF),
                          status: widget.plant.needsWater
                              ? (widget.plant.daysUntilWatering < 0
                                  ? 'Overdue!'
                                  : 'Due today!')
                              : 'In ${widget.plant.daysUntilWatering}d',
                          urgent: widget.plant.needsWater,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _CareStatusCard(
                          icon: Icons.eco_rounded,
                          label: 'Fertilize',
                          color: const Color(0xFF88A63C),
                          bg: const Color(0xFFF0F7E0),
                          status: widget.plant.needsFertilizer
                              ? (widget.plant.daysUntilFertilizing < 0
                                  ? 'Overdue!'
                                  : 'Due today!')
                              : 'In ${widget.plant.daysUntilFertilizing}d',
                          urgent: widget.plant.needsFertilizer,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _CareStatusCard(
                          icon: Icons.wb_sunny_rounded,
                          label: 'Light',
                          color: kSun,
                          bg: const Color(0xFFFFF8E1),
                          status: widget.plant.lightRequirement,
                          urgent: false,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  // ── Quick action buttons ───────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.water_drop_outlined,
                          label: 'Water Now',
                          color: const Color(0xFF3A9EDD),
                          onTap: () async {
                            await PlantService().waterPlant(widget.plant.id);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text('${widget.plant.name} watered! 💧'),
                                backgroundColor: const Color(0xFF3A9EDD),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                                margin: const EdgeInsets.all(16),
                              ));
                            }
                          },
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.spa_outlined,
                          label: 'Fertilize',
                          color: const Color(0xFF88A63C),
                          onTap: () async {
                            await PlantService().fertilizePlant(widget.plant.id);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content:
                                    Text('${widget.plant.name} fertilized! 🌱'),
                                backgroundColor: const Color(0xFF88A63C),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14)),
                                margin: const EdgeInsets.all(16),
                              ));
                            }
                          },
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _ActionButton(
                          icon: Icons.camera_alt_outlined,
                          label: 'Diagnose',
                          color: kMedGreen,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddPlantScreen(
                                plantId: widget.plant.id,
                                initialPlantName: widget.plant.name,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  // ── Info cards ─────────────────────────────────────────
                  if (widget.plant.description.isNotEmpty) ...[
                    _InfoCard(
                      icon: Icons.description_outlined,
                      title: 'Description',
                      content: widget.plant.description,
                    ),
                    SizedBox(height: 12),
                  ],

                  if (widget.plant.notes.isNotEmpty) ...[
                    _InfoCard(
                      icon: Icons.sticky_note_2_outlined,
                      title: 'Notes',
                      content: widget.plant.notes,
                    ),
                    SizedBox(height: 12),
                  ],

                  // ── Care details row ───────────────────────────────────
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 3))
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.info_outline_rounded,
                                color: kMedGreen, size: 18),
                            SizedBox(width: 8),
                            Text('Care Details',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: context.appTextDark,
                                    fontSize: 15)),
                          ],
                        ),
                        SizedBox(height: 14),
                        _CareDetailRow(
                            icon: Icons.water_drop_outlined,
                            color: const Color(0xFF3A9EDD),
                            label: 'Watering',
                            value:
                                'Every ${widget.plant.wateringFrequencyDays} days'),
                        const Divider(color: kLightGreen, height: 20),
                        _CareDetailRow(
                            icon: Icons.eco_outlined,
                            color: const Color(0xFF88A63C),
                            label: 'Fertilizing',
                            value:
                                'Every ${widget.plant.fertilizerFrequencyDays} days'),
                        const Divider(color: kLightGreen, height: 20),
                        _CareDetailRow(
                            icon: Icons.wb_sunny_outlined,
                            color: kSun,
                            label: 'Light',
                            value: widget.plant.lightRequirement),
                        const Divider(color: kLightGreen, height: 20),
                        _CareDetailRow(
                            icon: Icons.home_outlined,
                            color: kMedGreen,
                            label: 'Location',
                            value: widget.plant.room),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),

                  // ── Growth tracking button ─────────────────────────────
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) =>
                              GrowthTrackingScreen(plant: widget.plant)),
                    ),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [kDarkGreen, kMedGreen],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                              color: kDarkGreen.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 5))
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.timeline_rounded,
                              color: Colors.white, size: 26),
                          SizedBox(width: 14),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Growth Timeline',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15)),
                              Text('Track your plant\'s progress',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 12)),
                            ],
                          ),
                          Spacer(),
                          Icon(Icons.arrow_forward_ios_rounded,
                              color: Colors.white70, size: 16),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 24),

                  // ── Diagnosis history ──────────────────────────────────
                  Row(
                    children: [
                      Icon(Icons.biotech_outlined, color: kMedGreen, size: 20),
                      SizedBox(width: 8),
                      Text('Diagnoses',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: context.appTextDark)),
                    ],
                  ),
                  SizedBox(height: 12),

                  StreamBuilder<List<DiagnosisHistoryItemModel>>(
                    stream: DiagnosisService().getDiagnosesStream(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return Center(
                            child: CircularProgressIndicator(
                                color: kMedGreen));
                      }

                      final allDiagnoses = snapshot.data ?? [];
                      final plantDiagnoses = allDiagnoses
                          .where((d) => d.plantId == widget.plant.id)
                          .toList();

                      if (plantDiagnoses.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: kLightGreen,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.info_outline_rounded,
                                  color: kMedGreen, size: 24),
                              SizedBox(width: 12),
                              Text('No diagnoses yet.',
                                  style: TextStyle(
                                      color: kDarkGreen,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        );
                      }

                      return Column(
                        children: plantDiagnoses.map((diagnosis) {
                          final isHealthy = diagnosis.diseaseName
                              .toLowerCase()
                              .contains('healthy');
                          final statusColor =
                              isHealthy ? kMedGreen : kDanger;

                          return GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DiagnosisResultScreen(
                                  plantId: diagnosis.plantId,
                                  imagePath: diagnosis.imagePath,
                                  imageUrl: diagnosis.imageUrl,
                                  plantName: diagnosis.plantName,
                                  diseaseName: diagnosis.diseaseName,
                                  confidence: diagnosis.confidence,
                                  status: diagnosis.status,
                                  note: diagnosis.note,
                                  fromHistory: true,
                                ),
                              ),
                            ),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3))
                                ],
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: diagnosis.imageUrl.isNotEmpty
                                        ? CachedNetworkImage(
                                            imageUrl: diagnosis.imageUrl,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                            errorWidget: (_, __, ___) =>
                                                Container(
                                              width: 60,
                                              height: 60,
                                              color: kLightGreen,
                                              child: Icon(
                                                  Icons.image_not_supported_outlined,
                                                  color: kMedGreen),
                                            ),
                                          )
                                        : Container(
                                            width: 60,
                                            height: 60,
                                            color: kLightGreen,
                                            child: Icon(
                                                Icons.biotech_outlined,
                                                color: kMedGreen),
                                          ),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          diagnosis.diseaseName,
                                          style: TextStyle(
                                            color: statusColor,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(height: 3),
                                        Text(
                                          diagnosis.confidencePercentage,
                                          style: TextStyle(
                                              color: context.appTextGrey, fontSize: 12),
                                        ),
                                        Text(
                                          _timeAgo(diagnosis.diagnosedAt),
                                          style: TextStyle(
                                              color: context.appTextGrey, fontSize: 11),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.12),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(Icons.arrow_forward_ios_rounded,
                                        size: 13, color: statusColor),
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
          ),
        ],
      ),
    );
  }
}

class _HeroBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _HeroBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.35),
              borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      );
}

class _HealthBadge extends StatelessWidget {
  final String status;
  const _HealthBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final isHealthy = status.toLowerCase() == 'healthy';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isHealthy
            ? Colors.green.withOpacity(0.82)
            : kDanger.withOpacity(0.82),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isHealthy ? Icons.check_circle_rounded : Icons.warning_rounded,
              color: Colors.white, size: 12),
          SizedBox(width: 4),
          Text(status,
              style: TextStyle(
                  color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _CareStatusCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final String status;
  final bool urgent;

  const _CareStatusCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
    required this.status,
    required this.urgent,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: urgent ? Border.all(color: color.withOpacity(0.5)) : null,
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            SizedBox(height: 5),
            Text(label,
                style: TextStyle(
                    color: color, fontSize: 10, fontWeight: FontWeight.w600)),
            SizedBox(height: 3),
            Text(status,
                style: TextStyle(
                    color: urgent ? color : kTextGrey,
                    fontSize: 11,
                    fontWeight:
                        urgent ? FontWeight.bold : FontWeight.normal),
                textAlign: TextAlign.center),
          ],
        ),
      );
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 22),
              SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                      color: color, fontSize: 11, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  const _InfoCard(
      {required this.icon, required this.title, required this.content});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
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
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                      color: kLightGreen,
                      borderRadius: BorderRadius.circular(10)),
                  child: Icon(icon, color: kDarkGreen, size: 16),
                ),
                SizedBox(width: 10),
                Text(title,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: context.appTextDark,
                        fontSize: 14)),
              ],
            ),
            SizedBox(height: 10),
            const Divider(color: kLightGreen, height: 1),
            SizedBox(height: 10),
            Text(content,
                style: TextStyle(
                    color: context.appTextGrey, fontSize: 13, height: 1.6)),
          ],
        ),
      );
}

class _CareDetailRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _CareDetailRow(
      {required this.icon,
      required this.color,
      required this.label,
      required this.value});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: color, size: 16),
          ),
          SizedBox(width: 10),
          Text(label,
              style: TextStyle(color: context.appTextGrey, fontSize: 13)),
          Spacer(),
          Text(value,
              style: TextStyle(
                  color: context.appTextDark,
                  fontSize: 13,
                  fontWeight: FontWeight.w600)),
        ],
      );
}
