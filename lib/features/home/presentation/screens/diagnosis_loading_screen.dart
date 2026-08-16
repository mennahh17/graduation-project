import 'dart:math';
import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';

class DiagnosisLoadingScreen extends StatefulWidget {
  final Future<Map<String, dynamic>> diagnosisFuture;
  final String plantName;
  final String imagePath;

  const DiagnosisLoadingScreen({
    super.key,
    required this.diagnosisFuture,
    required this.plantName,
    required this.imagePath,
  });

  @override
  State<DiagnosisLoadingScreen> createState() => _DiagnosisLoadingScreenState();
}

class _DiagnosisLoadingScreenState extends State<DiagnosisLoadingScreen>
    with TickerProviderStateMixin {

  late AnimationController _pulseCtrl;
  late AnimationController _rotateCtrl;
  late AnimationController _scanCtrl;
  late AnimationController _msgCtrl;

  late Animation<double> _pulseAnim;
  late Animation<double> _rotateAnim;
  late Animation<double> _scanAnim;
  late Animation<double> _msgFadeAnim;

  int _msgIndex = 0;
  static const _messages = [
    'Initializing AI model...',
    'Analyzing leaf texture...',
    'Detecting patterns...',
    'Checking disease signatures...',
    'Processing results...',
    'Almost done...',
  ];

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
        CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _rotateCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat();
    _rotateAnim = Tween<double>(begin: 0, end: 2 * pi).animate(_rotateCtrl);

    _scanCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _scanAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _scanCtrl, curve: Curves.easeInOut));

    _msgCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _msgFadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_msgCtrl);
    _msgCtrl.forward();

    _startMessageCycle();
    _runDiagnosis();
  }

  void _startMessageCycle() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 1300));
      if (!mounted) return false;
      await _msgCtrl.reverse();
      if (!mounted) return false;
      setState(() => _msgIndex = (_msgIndex + 1) % _messages.length);
      _msgCtrl.forward();
      return mounted;
    });
  }

  Future<void> _runDiagnosis() async {
    try {
      final results = await Future.wait([
        widget.diagnosisFuture,
        Future.delayed(const Duration(seconds: 3)),
      ]);
      if (!mounted) return;
      Navigator.of(context).pop(results[0] as Map<String, dynamic>);
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop({'error': e.toString()});
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _rotateCtrl.dispose();
    _scanCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Gradient background ────────────────────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D2E1C), kDarkGreen, Color(0xFF1B5E3B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // ── Background particles ───────────────────────────────────────
          ...List.generate(6, (i) => _FloatingParticle(index: i)),

          // ── Main content ───────────────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                Spacer(),

                // ── AI Robot / Scanner ─────────────────────────────────
                SizedBox(
                  width: 260,
                  height: 260,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer rotating ring
                      AnimatedBuilder(
                        animation: _rotateAnim,
                        builder: (_, __) => Transform.rotate(
                          angle: _rotateAnim.value,
                          child: CustomPaint(
                            size: const Size(240, 240),
                            painter: _DashedCirclePainter(
                              color: kMedGreen.withValues(alpha: 0.5),
                              dashes: 12,
                            ),
                          ),
                        ),
                      ),
                      // Reverse rotating ring
                      AnimatedBuilder(
                        animation: _rotateAnim,
                        builder: (_, __) => Transform.rotate(
                          angle: -_rotateAnim.value * 0.6,
                          child: CustomPaint(
                            size: const Size(200, 200),
                            painter: _DashedCirclePainter(
                              color: Colors.white.withValues(alpha: 0.2),
                              dashes: 8,
                            ),
                          ),
                        ),
                      ),
                      // Pulsing glow
                      AnimatedBuilder(
                        animation: _pulseAnim,
                        builder: (_, __) => Transform.scale(
                          scale: _pulseAnim.value,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: kMedGreen.withValues(alpha: 0.15),
                              boxShadow: [
                                BoxShadow(
                                  color: kMedGreen.withValues(alpha: 0.4),
                                  blurRadius: 40,
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Center robot face
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              kMedGreen.withValues(alpha: 0.3),
                              kDarkGreen.withValues(alpha: 0.8),
                            ],
                          ),
                          border: Border.all(color: kMedGreen, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: kMedGreen.withValues(alpha: 0.4),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Robot "eyes"
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedBuilder(
                                  animation: _pulseCtrl,
                                  builder: (_, __) => Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color.lerp(
                                        const Color(0xFF00FF88),
                                        Colors.white,
                                        _pulseCtrl.value,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF00FF88).withValues(alpha: 0.8),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: 16),
                                AnimatedBuilder(
                                  animation: _pulseCtrl,
                                  builder: (_, __) => Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color.lerp(
                                        const Color(0xFF00FF88),
                                        Colors.white,
                                        1 - _pulseCtrl.value,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: const Color(0xFF00FF88).withValues(alpha: 0.8),
                                          blurRadius: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            // Robot "mouth" scan line
                            AnimatedBuilder(
                              animation: _scanAnim,
                              builder: (_, __) => Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(2),
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFF00FF88).withValues(alpha: _scanAnim.value),
                                      Colors.white.withValues(alpha: _scanAnim.value * 0.6),
                                      const Color(0xFF00FF88).withValues(alpha: _scanAnim.value),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 6),
                            Icon(
                              Icons.biotech_outlined,
                              color: Colors.white.withValues(alpha: 0.7),
                              size: 22,
                            ),
                          ],
                        ),
                      ),

                      // Scan beam overlay on the robot
                      AnimatedBuilder(
                        animation: _scanAnim,
                        builder: (_, __) => Positioned(
                          top: 60 + (_scanAnim.value * 140),
                          left: 60,
                          right: 60,
                          child: Container(
                            height: 2,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  const Color(0xFF00FF88).withValues(alpha: 0.8),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 32),

                // ── Title ──────────────────────────────────────────────
                Text(
                  'AI Analyzing...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  widget.plantName,
                  style: TextStyle(
                    color: kMedGreen.withValues(alpha: 0.9),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: 28),

                // ── Animated message ───────────────────────────────────
                FadeTransition(
                  opacity: _msgFadeAnim,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: kMedGreen.withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Color(0xFF00FF88),
                          ),
                        ),
                        SizedBox(width: 10),
                        Text(
                          _messages[_msgIndex],
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 32),

                // ── Progress dots ──────────────────────────────────────
                AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (_, __) => Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (i) {
                      final active = (_msgIndex % 5) == i;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 20 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? const Color(0xFF00FF88)
                              : Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                ),

                Spacer(),

                // ── Bottom hint ────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Text(
                    'Powered by PlantX AI 🌿',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Floating particle widget ─────────────────────────────────────────────────
class _FloatingParticle extends StatefulWidget {
  final int index;
  const _FloatingParticle({required this.index});

  @override
  State<_FloatingParticle> createState() => _FloatingParticleState();
}

class _FloatingParticleState extends State<_FloatingParticle>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late double _x, _y, _size;

  @override
  void initState() {
    super.initState();
    final rng = Random(widget.index * 31);
    _x = rng.nextDouble();
    _y = rng.nextDouble();
    _size = 4 + rng.nextDouble() * 8;

    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3 + (widget.index % 3)),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Positioned(
        left: _x * screen.width,
        top: _y * screen.height + (_ctrl.value * 30 - 15),
        child: Opacity(
          opacity: 0.15 + _ctrl.value * 0.2,
          child: Container(
            width: _size,
            height: _size,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF52B788),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Dashed circle painter ────────────────────────────────────────────────────
class _DashedCirclePainter extends CustomPainter {
  final Color color;
  final int dashes;

  _DashedCirclePainter({required this.color, required this.dashes});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 2;
    final dashAngle = (2 * pi) / dashes;
    final gapRatio = 0.4;

    for (int i = 0; i < dashes; i++) {
      final startAngle = i * dashAngle;
      final sweepAngle = dashAngle * (1 - gapRatio);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}
