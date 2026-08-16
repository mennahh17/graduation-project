import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import 'package:grad_project/core/widgets/animated_button.dart';
import 'package:grad_project/core/widgets/app_notify.dart';
import '../../data/services/diagnosis_service.dart';
import 'diagnosis_history_screen.dart';
import 'add_plant_screen.dart';
import 'add_plant_profile_screen.dart';

class DiagnosisResultScreen extends StatefulWidget {
  final String? plantId;
  final String imagePath;
  final String plantName;
  final String diseaseName;
  final double confidence;
  final String status;
  final String note;
  final bool fromHistory;
  final String imageUrl;

  const DiagnosisResultScreen({
    super.key,
    this.plantId,
    required this.imagePath,
    required this.plantName,
    required this.diseaseName,
    required this.confidence,
    required this.status,
    required this.note,
    this.fromHistory = false,
    this.imageUrl = '',
  });

  @override
  State<DiagnosisResultScreen> createState() => _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends State<DiagnosisResultScreen> {
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_saved || widget.fromHistory || _isWrongPlant) return;
      try {
        await DiagnosisService().saveDiagnosis(
          plantName: widget.plantName,
          diseaseName: widget.diseaseName,
          confidence: widget.confidence,
          localImagePath: widget.imagePath,
          status: widget.status,
          note: widget.note,
          plantId: widget.plantId,
        );
        _saved = true;
        if (mounted) AppNotify.success(context, 'Diagnosis saved to history', title: 'Saved!');
      } catch (_) {
        if (mounted) AppNotify.warning(context, 'Result shown but could not be saved', title: 'Warning');
      }
    });
  }

  bool get _isHealthy => widget.diseaseName.toLowerCase().contains('healthy');
  bool get _isUncertain => widget.diseaseName.toLowerCase().contains('uncertain');
  bool get _isWrongPlant => widget.diseaseName.toLowerCase().contains('wrong plant');

  Color get _statusColor {
    if (_isHealthy) return kMedGreen;
    if (_isUncertain || _isWrongPlant) return kWarning;
    return kDanger;
  }

  Color _statusBg(BuildContext ctx) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    if (_isHealthy) return isDark ? const Color(0xFF0F2A18) : kLightGreen;
    if (_isUncertain || _isWrongPlant) return isDark ? const Color(0xFF2A1F00) : const Color(0xFFFFF3E0);
    return isDark ? const Color(0xFF2A0A0A) : const Color(0xFFFFEBEE);
  }

  IconData get _statusIcon {
    if (_isHealthy) return Icons.check_circle_rounded;
    if (_isUncertain) return Icons.help_rounded;
    if (_isWrongPlant) return Icons.swap_horiz_rounded;
    return Icons.warning_rounded;
  }

  String get _statusLabel {
    if (_isHealthy) return 'Healthy Plant ✓';
    if (_isUncertain) return 'Uncertain';
    if (_isWrongPlant) return 'Wrong Plant';
    return 'Disease Detected';
  }

  List<String> _getTreatmentSteps(String disease) {
    const steps = {
      "Apple Scab": [
        "Remove and dispose of all infected leaves and fruit from the ground.",
        "Apply a fungicide (captan or myclobutanil) starting at bud break.",
        "Prune branches to improve air circulation inside the canopy.",
        "Avoid overhead irrigation — water at the base of the tree.",
        "Apply dormant oil spray in late winter before buds open.",
      ],
      "Apple Black Rot": [
        "Cut out all cankers on branches 15 cm below the infected area.",
        "Remove mummified fruit from the tree and surrounding soil.",
        "Apply copper-based fungicide after pruning.",
        "Ensure proper drainage around the root zone.",
        "Dispose of all infected debris — do NOT compost.",
      ],
      "Apple Cedar Apple Rust": [
        "Remove any nearby cedar/juniper trees if possible.",
        "Apply preventive fungicide (myclobutanil) before infection period.",
        "Prune out galls from cedar trees in late winter.",
        "Water plants in the morning so leaves dry quickly.",
        "Choose rust-resistant apple varieties for future planting.",
      ],
      "Apple Healthy": [
        "Continue regular watering schedule.",
        "Monitor leaves weekly for early signs of disease.",
        "Apply balanced fertilizer in early spring.",
        "Prune dead branches to keep the canopy healthy.",
      ],
      "Potato Early Blight": [
        "Remove and destroy infected lower leaves immediately.",
        "Apply chlorothalonil or mancozeb fungicide every 7-10 days.",
        "Rotate crops — avoid planting potatoes in the same spot each year.",
        "Mulch around plants to reduce soil splash onto leaves.",
        "Increase plant spacing to improve air circulation.",
      ],
      "Potato Late Blight": [
        "Remove and burn all infected plant material immediately.",
        "Apply metalaxyl or copper-based fungicide at first sign.",
        "Avoid overhead irrigation completely.",
        "Hill soil up around potato bases to protect tubers.",
        "Harvest tubers early if blight is severe to prevent rot.",
      ],
      "Potato Healthy": [
        "Maintain consistent watering — avoid waterlogging.",
        "Apply balanced NPK fertilizer every 3-4 weeks.",
        "Monitor for pest damage and treat promptly.",
        "Hill soil around plants as they grow.",
      ],
      "Tomato Bacterial Spot": [
        "Apply copper-based bactericide at first sign of symptoms.",
        "Avoid working with plants when they are wet.",
        "Remove and dispose of heavily infected leaves.",
        "Use drip irrigation instead of overhead sprinklers.",
        "Rotate tomato crops to different beds each season.",
      ],
      "Tomato Early Blight": [
        "Remove infected lower leaves and dispose of them.",
        "Apply mancozeb or chlorothalonil fungicide every 7 days.",
        "Mulch around plants to prevent soil splash.",
        "Water at the base — avoid wetting foliage.",
        "Space plants adequately to allow airflow.",
      ],
      "Tomato Late Blight": [
        "Remove and destroy ALL infected plant material immediately.",
        "Apply metalaxyl-based fungicide at first detection.",
        "Stop overhead watering completely.",
        "Increase spacing between plants for airflow.",
        "If severe, remove the entire plant to prevent spread.",
      ],
      "Tomato Leaf Mold": [
        "Reduce humidity in greenhouse or tunnel by improving ventilation.",
        "Apply chlorothalonil or copper fungicide.",
        "Remove and dispose of infected leaves carefully.",
        "Avoid watering late in the day.",
        "Space plants wider apart to allow air circulation.",
      ],
      "Tomato Septoria Leaf Spot": [
        "Remove infected leaves at first appearance.",
        "Apply mancozeb or copper fungicide every 7-10 days.",
        "Mulch heavily to reduce soil splash.",
        "Avoid handling wet plants.",
        "Rotate crops — don't plant tomatoes in the same spot for 2+ years.",
      ],
      "Tomato Spider Mites": [
        "Spray plants with a strong stream of water to dislodge mites.",
        "Apply neem oil or insecticidal soap spray to all leaf surfaces.",
        "Increase humidity around plants — mites hate moisture.",
        "Introduce predatory mites as biological control.",
        "Remove heavily infested leaves to reduce population.",
      ],
      "Tomato Target Spot": [
        "Remove infected leaves immediately and dispose safely.",
        "Apply azoxystrobin or difenoconazole fungicide.",
        "Ensure good air circulation between plants.",
        "Avoid wetting leaves when watering.",
        "Apply preventive fungicide at transplanting time.",
      ],
      "Tomato Yellow Leaf Curl Virus": [
        "Remove and destroy infected plants immediately — no cure exists.",
        "Control whitefly populations with yellow sticky traps.",
        "Apply insecticide to control whitefly vectors.",
        "Cover young seedlings with fine mesh netting.",
        "Plant virus-resistant tomato varieties in future seasons.",
      ],
      "Tomato Mosaic Virus": [
        "Remove and destroy infected plants — no chemical cure.",
        "Wash hands thoroughly after handling infected plants.",
        "Disinfect tools with bleach solution between uses.",
        "Control aphid and thrip populations that spread the virus.",
        "Plant resistant varieties in future seasons.",
      ],
      "Tomato Healthy": [
        "Water deeply 2-3 times per week at the base.",
        "Apply balanced fertilizer every 2 weeks during fruiting.",
        "Stake or cage plants for proper support.",
        "Monitor weekly for early signs of pests or disease.",
      ],
    };
    return steps[disease] ?? [
      "Isolate the affected plant from healthy ones.",
      "Remove visibly infected leaves or parts.",
      "Consult a local plant expert or nursery for identification.",
      "Apply appropriate fungicide or treatment based on diagnosis.",
      "Monitor the plant daily and adjust care as needed.",
    ];
  }

  String _getDiseaseDescription(String disease) {
    const descriptions = {
      // ── Apple ──────────────────────────────────────────────────────────────
      "Apple Scab":
          "Apple scab appears as olive-green to brown velvety spots on leaves and fruit. Caused by the fungus Venturia inaequalis. Spreads rapidly during cool, wet spring weather.",
      "Apple Black Rot":
          "Black rot causes circular brown lesions on leaves and dark sunken rotting spots on fruit. Infected branches develop cankers. Caused by the fungus Botryosphaeria obtusa.",
      "Apple Cedar Apple Rust":
          "Cedar apple rust creates bright orange-yellow spots on leaves and fruit. The fungus alternates between apple and cedar trees. Appears in spring when orange galls on cedar release spores.",
      "Apple Healthy":
          "Your apple tree looks excellent! No signs of disease detected. Continue regular watering, pruning, and seasonal monitoring.",

      // ── Potato ─────────────────────────────────────────────────────────────
      "Potato Early Blight":
          "Early blight shows as dark brown concentric rings forming a target-like pattern on older leaves. Caused by the fungus Alternaria solani. Spreads in warm, humid conditions.",
      "Potato Late Blight":
          "Late blight appears as dark, water-soaked lesions on leaves that quickly spread. Caused by Phytophthora infestans — the same pathogen that caused the Irish Famine.",
      "Potato Healthy":
          "Your potato plant looks healthy! Continue monitoring for any discoloration or unusual spots.",

      // ── Tomato ─────────────────────────────────────────────────────────────
      "Tomato Bacterial Spot":
          "Bacterial spot causes small, dark, water-soaked lesions on leaves and fruit. It thrives in warm, wet conditions and spreads through rain splash.",
      "Tomato Early Blight":
          "Early blight creates dark brown spots with concentric rings on lower leaves. Caused by the fungus Alternaria solani.",
      "Tomato Late Blight":
          "Late blight produces gray-green water-soaked lesions that turn brown and papery. Spreads rapidly in cool, wet weather.",
      "Tomato Leaf Mold":
          "Leaf mold appears as pale green-yellow spots on the upper leaf surface with olive-green mold on the underside. Common in humid greenhouses.",
      "Tomato Septoria Leaf Spot":
          "Septoria leaf spot shows as small circular spots with dark borders and light gray centers, often with tiny black dots inside.",
      "Tomato Spider Mites":
          "Spider mites cause yellow stippling on leaves and fine webbing on the undersides. They thrive in hot, dry conditions and reproduce very rapidly.",
      "Tomato Target Spot":
          "Target spot creates brown circular lesions with concentric rings, similar to a bullseye. Caused by the fungus Corynespora cassiicola.",
      "Tomato Yellow Leaf Curl Virus":
          "This viral disease causes leaves to curl upward and yellow, with severely stunted growth. Transmitted by whiteflies — no chemical cure exists.",
      "Tomato Mosaic Virus":
          "Mosaic virus causes mottled yellow-green patterns on leaves with distorted growth. Spreads through contact with infected plants and contaminated tools.",
      "Tomato Healthy":
          "Your tomato plant is in excellent condition! No signs of disease detected. Keep up your care routine.",
    };
    return descriptions[disease] ?? "Disease detected on your plant. Follow the recommendations below for treatment.";
  }

  Widget _buildImage() {
    if (widget.fromHistory && widget.imageUrl.isNotEmpty) {
      return CachedNetworkImage(imageUrl: widget.imageUrl, width: double.infinity, fit: BoxFit.cover,
          errorWidget: (_, __, ___) => _imgFallback());
    }
    if (widget.imagePath.isNotEmpty) {
      return Image.file(File(widget.imagePath), width: double.infinity, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _imgFallback());
    }
    return _imgFallback();
  }

  Widget _imgFallback() => Container(
    height: 260, color: kLightGreen,
    child: Center(child: Icon(Icons.image_not_supported_outlined, size: 60, color: kMedGreen)),
  );

  @override
  Widget build(BuildContext context) {
    final confidencePct = (widget.confidence * 100).toStringAsFixed(0);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          // ── Hero image ──────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Stack(
              children: [
                SizedBox(
                  height: 300,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                    child: _buildImage(),
                  ),
                ),
                // Gradient overlay
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black.withValues(alpha: 0.35), Colors.transparent],
                      ),
                    ),
                  ),
                ),
                // Back button
                Positioned(
                  top: MediaQuery.of(context).viewPadding.top + 12,
                  left: 16,
                  child: GestureDetector(
                    onTap: () {
                      if (widget.fromHistory) Navigator.pop(context);
                      else Navigator.popUntil(context, (r) => r.isFirst);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                    ),
                  ),
                ),
                // Status badge on image
                Positioned(
                  bottom: 16, left: 16, right: 16,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: _statusColor.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_statusIcon, color: Colors.white, size: 16),
                            SizedBox(width: 6),
                            Text(_statusLabel, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Plant + disease ────────────────────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(widget.plantName,
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: context.appTextDark)),
                            SizedBox(height: 4),
                            Text(widget.diseaseName,
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _statusColor)),
                          ],
                        ),
                      ),
                      // Confidence circle
                      Container(
                        width: 72, height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: _statusColor, width: 3),
                          color: _statusBg(context),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('$confidencePct%',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _statusColor)),
                            Text('conf.', style: TextStyle(fontSize: 9, color: _statusColor.withValues(alpha: 0.7))),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16),

                  // ── Confidence bar ────────────────────────────────────
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Confidence Level', style: TextStyle(fontWeight: FontWeight.w600, color: context.appTextDark, fontSize: 13)),
                          Text('$confidencePct%', style: TextStyle(fontWeight: FontWeight.bold, color: _statusColor, fontSize: 13)),
                        ],
                      ),
                      SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: widget.confidence,
                          backgroundColor: kLightGreen,
                          valueColor: AlwaysStoppedAnimation<Color>(_statusColor),
                          minHeight: 10,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  // ── Disease info card ─────────────────────────────────
                  _InfoCard(
                    icon: Icons.info_outline_rounded,
                    color: const Color(0xFF3A9EDD),
                    title: 'About This Result',
                    content: _getDiseaseDescription(widget.diseaseName),
                  ),

                  SizedBox(height: 14),

                  // ── Recommendations card ──────────────────────────────
                  if (widget.note.isNotEmpty) ...[
                    _InfoCard(
                      icon: Icons.lightbulb_outline_rounded,
                      color: kWarning,
                      title: 'Recommendations',
                      content: widget.note,
                    ),
                    SizedBox(height: 14),
                  ],

                  // ── Treatment steps ───────────────────────────────────
                  if (!_isHealthy)
                    _TreatmentStepsCard(
                      steps: _getTreatmentSteps(widget.diseaseName),
                    ),

                  if (!_isHealthy) SizedBox(height: 14),

                  SizedBox(height: 10),

                  // ── Add to My Plants (if not linked) ─────────────────
                  if (!widget.fromHistory && (widget.plantId == null || widget.plantId!.isEmpty))
                    _AddToMyPlantsCard(plantName: widget.plantName),

                  if (!widget.fromHistory && (widget.plantId == null || widget.plantId!.isEmpty))
                    SizedBox(height: 14),

                  // ── Actions ───────────────────────────────────────────
                  if (!widget.fromHistory)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DiagnosisHistoryScreen())),
                            icon: Icon(Icons.history_rounded, size: 18),
                            label: Text('View History'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: kDarkGreen,
                              side: const BorderSide(color: kDarkGreen),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: AppPrimaryButton(
                            label: 'Home',
                            onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                            icon: Icons.home_rounded,
                            height: 48,
                          ),
                        ),
                      ],
                    )
                  else
                    Column(
                      children: [
                        // ── Re-diagnose banner ──────────────────────────
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1B3A2D), kDarkGreen],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12)),
                                child: Icon(Icons.camera_alt_outlined,
                                    color: Colors.white, size: 24),
                              ),
                              SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Check Again 📸',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15)),
                                    SizedBox(height: 3),
                                    Text('Take a new photo to see if the plant improved',
                                        style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 12)),
                                  ],
                                ),
                              ),
                              AnimatedPressButton(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddPlantScreen(
                                      plantId: widget.plantId,
                                      initialPlantName: widget.plantName,
                                    ),
                                  ),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                      color: kMedGreen,
                                      borderRadius: BorderRadius.circular(12)),
                                  child: Text('Start',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 12),
                        AppPrimaryButton(
                          label: 'Back to History',
                          onPressed: () => Navigator.pop(context),
                          icon: Icons.arrow_back_rounded,
                        ),
                      ],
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

// ── Add to My Plants suggestion card ─────────────────────────────────────────
class _AddToMyPlantsCard extends StatefulWidget {
  final String plantName;
  const _AddToMyPlantsCard({required this.plantName});

  @override
  State<_AddToMyPlantsCard> createState() => _AddToMyPlantsCardState();
}

class _AddToMyPlantsCardState extends State<_AddToMyPlantsCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    _slide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .chain(CurveTween(curve: Curves.easeOutCubic))
        .animate(_ctrl);
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // strip emoji prefix added by AddPlantScreen (e.g. "🍅 Tomato" → "Tomato")
  String get _cleanName {
    final n = widget.plantName.trim();
    return n.length > 2 && n.codeUnitAt(0) > 127
        ? n.substring(n.indexOf(' ') + 1).trim()
        : n;
  }

  @override
  Widget build(BuildContext context) {
    if (_dismissed) return const SizedBox.shrink();
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F7E0),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: kMedGreen.withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                  color: kMedGreen.withOpacity(0.12),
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
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: kMedGreen.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.add_circle_outline_rounded,
                        color: kDarkGreen, size: 20),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This plant isn\'t in your list yet',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: context.appTextDark,
                          fontSize: 14),
                    ),
                  ),
                  // dismiss X
                  GestureDetector(
                    onTap: () => setState(() => _dismissed = true),
                    child: Icon(Icons.close_rounded,
                        color: context.appTextGrey, size: 18),
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                'Add "$_cleanName" to My Plants to track its watering, '
                'fertilizing, and get linked diagnoses.',
                style: TextStyle(
                    color: context.appTextGrey, fontSize: 12, height: 1.5),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddPlantProfileScreen(
                            initialName: _cleanName,
                          ),
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        decoration: BoxDecoration(
                          color: kDarkGreen,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.local_florist_outlined,
                                color: Colors.white, size: 16),
                            SizedBox(width: 6),
                            Text('Add to My Plants',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => setState(() => _dismissed = true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 11, horizontal: 16),
                      decoration: BoxDecoration(
                        color: kLightGreen,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text('Maybe later',
                          style: TextStyle(
                              color: kDarkGreen,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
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
}

class _TreatmentStepsCard extends StatefulWidget {
  final List<String> steps;
  const _TreatmentStepsCard({required this.steps});

  @override
  State<_TreatmentStepsCard> createState() => _TreatmentStepsCardState();
}

class _TreatmentStepsCardState extends State<_TreatmentStepsCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.appCard,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: _expanded
                    ? const BorderRadius.vertical(top: Radius.circular(18))
                    : BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: kMedGreen.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.medical_services_outlined,
                        color: kDarkGreen, size: 18),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Treatment Steps',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: context.appTextDark,
                                fontSize: 15)),
                        Text('Tap to see step-by-step guide',
                            style: TextStyle(color: context.appTextGrey, fontSize: 11)),
                      ],
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 250),
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        color: kMedGreen, size: 24),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 280),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                children: widget.steps.asMap().entries.map((entry) {
                  final i = entry.key;
                  final step = entry.value;
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: kDarkGreen,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text('${i + 1}',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold)),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(step,
                              style: TextStyle(
                                  color: context.appTextDark, fontSize: 13, height: 1.55)),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String content;
  const _InfoCard({required this.icon, required this.color, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.appCard,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: color, size: 18),
              ),
              SizedBox(width: 10),
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: context.appTextDark, fontSize: 15)),
            ],
          ),
          SizedBox(height: 12),
          const Divider(color: kLightGreen, height: 1),
          SizedBox(height: 12),
          Text(content, style: TextStyle(color: context.appTextDark, fontSize: 14, height: 1.6)),
        ],
      ),
    );
  }
}
