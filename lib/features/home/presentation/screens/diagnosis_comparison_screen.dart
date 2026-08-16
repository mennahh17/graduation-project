import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import '../../data/models/diagnosis_history_item_model.dart';

class DiagnosisComparisonScreen extends StatefulWidget {
  final List<DiagnosisHistoryItemModel> diagnoses;

  const DiagnosisComparisonScreen({
    super.key,
    required this.diagnoses,
  });

  @override
  State<DiagnosisComparisonScreen> createState() =>
      _DiagnosisComparisonScreenState();
}

class _DiagnosisComparisonScreenState
    extends State<DiagnosisComparisonScreen>
    with SingleTickerProviderStateMixin {
  DiagnosisHistoryItemModel? _left;
  DiagnosisHistoryItemModel? _right;

  late final AnimationController _fadeCtrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _fade = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeIn);
    if (widget.diagnoses.length >= 2) {
      _left = widget.diagnoses[0];
      _right = widget.diagnoses[1];
    }
    _fadeCtrl.forward();
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  Color _statusColor(String disease) {
    if (disease.toLowerCase().contains('healthy')) return kMedGreen;
    if (disease.toLowerCase().contains('uncertain')) return kWarning;
    return kDanger;
  }

  IconData _statusIcon(String disease) {
    if (disease.toLowerCase().contains('healthy')) {
      return Icons.check_circle_rounded;
    }
    if (disease.toLowerCase().contains('uncertain')) {
      return Icons.help_rounded;
    }
    return Icons.warning_rounded;
  }

  void _showPicker(bool isLeft) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollCtrl) => Column(
          children: [
            SizedBox(height: 12),
            Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(10))),
            SizedBox(height: 14),
            Text(isLeft ? 'Pick Left Diagnosis' : 'Pick Right Diagnosis',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: context.appTextDark)),
            SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                controller: scrollCtrl,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: widget.diagnoses.length,
                separatorBuilder: (_, __) => SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final d = widget.diagnoses[i];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isLeft) {
                          _left = d;
                        } else {
                          _right = d;
                        }
                      });
                      Navigator.pop(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kBg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kLightGreen),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: d.imageUrl.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: d.imageUrl,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorWidget: (_, __, ___) => _miniPlaceholder(),
                                  )
                                : _miniPlaceholder(),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.plantName,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: context.appTextDark,
                                        fontSize: 13)),
                                Text(d.diseaseName,
                                    style: TextStyle(
                                        color: _statusColor(d.diseaseName),
                                        fontSize: 11),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ─────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              decoration: const BoxDecoration(
                gradient: kMainGradient,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Icon(Icons.compare_rounded,
                        size: 80,
                        color: Colors.white.withOpacity(0.09)),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10)),
                          child: Icon(Icons.arrow_back_ios_new,
                              color: Colors.white, size: 18),
                        ),
                      ),
                      SizedBox(height: 12),
                      Text('Before & After Compare',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      Text(
                          'Pick two diagnoses to compare side by side',
                          style:
                              TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // ── Side-by-side cards ──────────────────────────────────────
            Expanded(
              child: FadeTransition(
                opacity: _fade,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                              child: _DiagnosisPanel(
                            item: _left,
                            label: 'Before',
                            statusColor: _left != null
                                ? _statusColor(_left!.diseaseName)
                                : kTextGrey,
                            statusIcon: _left != null
                                ? _statusIcon(_left!.diseaseName)
                                : Icons.question_mark_rounded,
                            onTap: () => _showPicker(true),
                          )),
                          SizedBox(width: 10),
                          Expanded(
                              child: _DiagnosisPanel(
                            item: _right,
                            label: 'After',
                            statusColor: _right != null
                                ? _statusColor(_right!.diseaseName)
                                : kTextGrey,
                            statusIcon: _right != null
                                ? _statusIcon(_right!.diseaseName)
                                : Icons.question_mark_rounded,
                            onTap: () => _showPicker(false),
                          )),
                        ],
                      ),

                      // ── Comparison summary ─────────────────────────
                      if (_left != null && _right != null) ...[
                        SizedBox(height: 20),
                        _ComparisonSummary(left: _left!, right: _right!),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniPlaceholder() => Container(
        width: 50,
        height: 50,
        color: kLightGreen,
        child: Icon(Icons.local_florist_outlined,
            color: kMedGreen, size: 20),
      );
}

class _DiagnosisPanel extends StatelessWidget {
  final DiagnosisHistoryItemModel? item;
  final String label;
  final Color statusColor;
  final IconData statusIcon;
  final VoidCallback onTap;

  const _DiagnosisPanel({
    required this.item,
    required this.label,
    required this.statusColor,
    required this.statusIcon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.07),
                blurRadius: 12,
                offset: const Offset(0, 4))
          ],
        ),
        child: Column(
          children: [
            // Label bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.12),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ),
            ),
            // Image
            ClipRRect(
              child: item?.imageUrl.isNotEmpty == true
                  ? CachedNetworkImage(
                      imageUrl: item!.imageUrl,
                      width: double.infinity,
                      height: 160,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => _placeholder(),
                    )
                  : _placeholder(),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(12),
              child: item == null
                  ? Column(
                      children: [
                        Icon(Icons.add_circle_outline,
                            color: kMedGreen, size: 28),
                        SizedBox(height: 6),
                        Text('Tap to select',
                            style: TextStyle(
                                color: context.appTextGrey, fontSize: 12)),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item!.plantName,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: context.appTextDark,
                              fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(statusIcon, color: statusColor, size: 13),
                            SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                item!.diseaseName,
                                style: TextStyle(
                                    color: statusColor,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                              color: kLightGreen,
                              borderRadius: BorderRadius.circular(8)),
                          child: Text(item!.confidencePercentage,
                              style: TextStyle(
                                  color: kDarkGreen,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => Container(
        width: double.infinity,
        height: 160,
        color: kLightGreen,
        child: Icon(Icons.local_florist_outlined,
            color: kMedGreen, size: 40),
      );
}

class _ComparisonSummary extends StatelessWidget {
  final DiagnosisHistoryItemModel left;
  final DiagnosisHistoryItemModel right;

  const _ComparisonSummary({required this.left, required this.right});

  @override
  Widget build(BuildContext context) {
    final leftHealthy = left.diseaseName.toLowerCase().contains('healthy');
    final rightHealthy = right.diseaseName.toLowerCase().contains('healthy');
    final improved = !leftHealthy && rightHealthy;
    final worsened = leftHealthy && !rightHealthy;
    final unchanged =
        left.diseaseName.toLowerCase() == right.diseaseName.toLowerCase();

    String summaryText;
    Color summaryColor;
    IconData summaryIcon;

    if (improved) {
      summaryText =
          'Great progress! The plant recovered from ${left.diseaseName} and is now healthy. 🎉';
      summaryColor = kMedGreen;
      summaryIcon = Icons.trending_up_rounded;
    } else if (worsened) {
      summaryText =
          'The plant was healthy before and now shows ${right.diseaseName}. Check treatment.';
      summaryColor = kDanger;
      summaryIcon = Icons.trending_down_rounded;
    } else if (unchanged) {
      summaryText = 'Both diagnoses show the same result. Monitor closely.';
      summaryColor = kWarning;
      summaryIcon = Icons.trending_flat_rounded;
    } else {
      summaryText =
          'Disease changed from ${left.diseaseName} to ${right.diseaseName}. Adjust treatment plan.';
      summaryColor = kWarning;
      summaryIcon = Icons.swap_horiz_rounded;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: summaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: summaryColor.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: summaryColor.withOpacity(0.2), shape: BoxShape.circle),
            child: Icon(summaryIcon, color: summaryColor, size: 24),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  improved
                      ? 'Plant Recovered!'
                      : worsened
                          ? 'Condition Worsened'
                          : unchanged
                              ? 'No Change Detected'
                              : 'Condition Changed',
                  style: TextStyle(
                      color: summaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 15),
                ),
                SizedBox(height: 5),
                Text(summaryText,
                    style: TextStyle(
                        color: summaryColor.withOpacity(0.85),
                        fontSize: 13,
                        height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
