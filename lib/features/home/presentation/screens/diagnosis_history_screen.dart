import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import '../../data/models/diagnosis_history_item_model.dart';
import '../../data/services/diagnosis_service.dart';
import 'add_plant_screen.dart';
import 'diagnosis_result_screen.dart';
import 'diagnosis_comparison_screen.dart';
// AddPlantScreen already imported above

class DiagnosisHistoryScreen extends StatelessWidget {
  DiagnosisHistoryScreen({super.key});

  String _timeAgo(DateTime dt) {
    final d = DateTime.now().difference(dt);
    if (d.inDays > 0) return '${d.inDays}d ago';
    if (d.inHours > 0) return '${d.inHours}h ago';
    if (d.inMinutes > 0) return '${d.inMinutes}m ago';
    return 'just now';
  }

  Color _statusColor(String status) {
    if (status.toLowerCase().contains('healthy')) return kMedGreen;
    if (status.toLowerCase().contains('uncertain')) return kWarning;
    return kDanger;
  }

  IconData _statusIcon(String status) {
    if (status.toLowerCase().contains('healthy')) return Icons.check_circle_outline_rounded;
    if (status.toLowerCase().contains('uncertain')) return Icons.help_outline_rounded;
    return Icons.warning_amber_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // ── Header ────────────────────────────────────────────────────
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).viewPadding.top + 14, 20, 24),
            decoration: const BoxDecoration(
              gradient: kMainGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Stack(
              children: [
                Positioned(right: -10, top: -5,
                    child: Icon(Icons.history_rounded, size: 100, color: Colors.white.withValues(alpha: 0.09))),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                      ),
                    ),
                    SizedBox(height: 14),
                    Text('Diagnosis History 🔬', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    Text('Your past plant diagnoses', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
                    SizedBox(height: 14),
                    // Compare button shown when there are items
                    StreamBuilder<List<DiagnosisHistoryItemModel>>(
                      stream: DiagnosisService().getDiagnosesStream(),
                      builder: (ctx, snap) {
                        final items = snap.data ?? [];
                        if (items.length < 2) return const SizedBox.shrink();
                        return GestureDetector(
                          onTap: () => Navigator.push(context,
                            MaterialPageRoute(builder: (_) => DiagnosisComparisonScreen(diagnoses: items))),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.compare_rounded, color: kDarkGreen, size: 16),
                                SizedBox(width: 6),
                                Text('Compare', style: TextStyle(color: kDarkGreen, fontWeight: FontWeight.w700, fontSize: 13)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // ── Content ───────────────────────────────────────────────────
          Expanded(
            child: StreamBuilder<List<DiagnosisHistoryItemModel>>(
              stream: DiagnosisService().getDiagnosesStream(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: kMedGreen));
                }

                if (snap.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline_rounded, size: 48, color: kDanger),
                        SizedBox(height: 12),
                        Text('Failed to load history', style: TextStyle(color: context.appTextDark, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  );
                }

                final items = snap.data ?? [];
                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: const BoxDecoration(color: kLightGreen, shape: BoxShape.circle),
                          child: Icon(Icons.biotech_outlined, size: 48, color: kDarkGreen),
                        ),
                        SizedBox(height: 20),
                        Text('No diagnoses yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.appTextDark)),
                        SizedBox(height: 8),
                        Text('Diagnose a plant to start your history', style: TextStyle(color: context.appTextGrey, fontSize: 13)),
                      ],
                    ),
                  );
                }

                // Stats summary
                final healthy = items.where((i) => i.diseaseName.toLowerCase().contains('healthy')).length;
                final diseased = items.length - healthy;
                final topDisease = (() {
                  final freq = <String, int>{};
                  for (final i in items) {
                    if (!i.diseaseName.toLowerCase().contains('healthy')) {
                      freq[i.diseaseName] = (freq[i.diseaseName] ?? 0) + 1;
                    }
                  }
                  if (freq.isEmpty) return null;
                  return freq.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
                })();

                return Column(
                  children: [
                    // Stats card
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 3))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.bar_chart_rounded, color: kMedGreen, size: 18),
                              SizedBox(width: 8),
                              Text('Diagnosis Stats', style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 14)),
                            ],
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(child: _StatBox(value: '${items.length}', label: 'Total', color: kMedGreen)),
                              SizedBox(width: 8),
                              Expanded(child: _StatBox(value: '$healthy', label: 'Healthy', color: kMedGreen)),
                              SizedBox(width: 8),
                              Expanded(child: _StatBox(value: '$diseased', label: 'Diseased', color: kDanger)),
                            ],
                          ),
                          if (topDisease != null) ...[
                            SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(12)),
                              child: Row(
                                children: [
                                  Icon(Icons.warning_amber_rounded, color: kWarning, size: 16),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text('Most common: $topDisease',
                                        style: TextStyle(color: kDarkGreen, fontSize: 12, fontWeight: FontWeight.w600)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final item = items[i];
                    final statusColor = _statusColor(item.diseaseName);

                    return GestureDetector(
                      onTap: () => Navigator.push(context, MaterialPageRoute(
                        builder: (_) => DiagnosisResultScreen(
                          imagePath: item.imagePath,
                          imageUrl: item.imageUrl,
                          plantName: item.plantName,
                          diseaseName: item.diseaseName,
                          confidence: item.confidence,
                          status: item.status,
                          note: item.note,
                          fromHistory: true,
                        ),
                      )),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4))],
                        ),
                        child: Row(
                          children: [
                            // Image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: item.imageUrl.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: item.imageUrl,
                                      width: 70, height: 70, fit: BoxFit.cover,
                                      placeholder: (_, __) => _imgPlaceholder(),
                                      errorWidget: (_, __, ___) => _imgPlaceholder(),
                                    )
                                  : _imgPlaceholder(),
                            ),
                            SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.plantName,
                                      style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 15)),
                                  SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(_statusIcon(item.diseaseName), color: statusColor, size: 14),
                                      SizedBox(width: 4),
                                      Expanded(
                                        child: Text(item.diseaseName,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(color: statusColor, fontSize: 13, fontWeight: FontWeight.w600)),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: kLightGreen,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(item.confidencePercentage,
                                            style: TextStyle(color: kDarkGreen, fontSize: 11, fontWeight: FontWeight.w600)),
                                      ),
                                      SizedBox(width: 8),
                                      Text(_timeAgo(item.diagnosedAt), style: TextStyle(color: context.appTextGrey, fontSize: 11)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.push(context, MaterialPageRoute(
                                builder: (_) => AddPlantScreen(
                                  plantId: item.plantId,
                                  initialPlantName: item.plantName,
                                ),
                              )),
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: kMedGreen.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(Icons.camera_alt_outlined,
                                    size: 16, color: kDarkGreen),
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: context.appTextGrey),
                          ],
                        ),
                      ),
                    );
                  },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddPlantScreen())),
        backgroundColor: kDarkGreen,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: Icon(Icons.add_a_photo_outlined),
        label: Text('New Diagnosis', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
    width: 70, height: 70,
    decoration: const BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.all(Radius.circular(14))),
    child: Icon(Icons.local_florist_outlined, color: kMedGreen, size: 28),
  );
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _StatBox({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: context.appTextGrey)),
          ],
        ),
      );
}
