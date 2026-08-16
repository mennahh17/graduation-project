import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';

enum NotifyType { success, error, warning, info }

class AppNotify {
  static OverlayEntry? _current;

  static void show(
    BuildContext context, {
    required String message,
    String? title,
    NotifyType type = NotifyType.success,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
  }) {
    _current?.remove();
    _current = null;

    final overlay = Overlay.of(context);
    late OverlayEntry entry;

    entry = OverlayEntry(
      builder: (_) => _NotifyWidget(
        message: message,
        title: title,
        type: type,
        icon: icon,
        onDismiss: () {
          entry.remove();
          if (_current == entry) _current = null;
        },
      ),
    );

    overlay.insert(entry);
    _current = entry;

    Future.delayed(duration, () {
      if (entry.mounted) {
        try { entry.remove(); } catch (_) {}
        if (_current == entry) _current = null;
      }
    });
  }

  static void success(BuildContext context, String message, {String? title}) =>
      show(context, message: message, title: title, type: NotifyType.success);

  static void error(BuildContext context, String message, {String? title}) =>
      show(context, message: message, title: title, type: NotifyType.error);

  static void warning(BuildContext context, String message, {String? title}) =>
      show(context, message: message, title: title, type: NotifyType.warning);

  static void info(BuildContext context, String message, {String? title}) =>
      show(context, message: message, title: title, type: NotifyType.info);
}

class _NotifyWidget extends StatefulWidget {
  final String message;
  final String? title;
  final NotifyType type;
  final IconData? icon;
  final VoidCallback onDismiss;

  const _NotifyWidget({
    required this.message,
    required this.type,
    required this.onDismiss,
    this.title,
    this.icon,
  });

  @override
  State<_NotifyWidget> createState() => _NotifyWidgetState();
}

class _NotifyWidgetState extends State<_NotifyWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slideAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
    _slideAnim = Tween<Offset>(begin: const Offset(0, -1.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _fadeAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  _Config get _config {
    switch (widget.type) {
      case NotifyType.success:
        return _Config(
          bg: kDarkGreen,
          icon: widget.icon ?? Icons.check_circle_rounded,
          iconBg: Colors.white.withValues(alpha: 0.2),
          iconColor: Colors.white,
        );
      case NotifyType.error:
        return _Config(
          bg: kDanger,
          icon: widget.icon ?? Icons.error_rounded,
          iconBg: Colors.white.withValues(alpha: 0.2),
          iconColor: Colors.white,
        );
      case NotifyType.warning:
        return _Config(
          bg: kWarning,
          icon: widget.icon ?? Icons.warning_amber_rounded,
          iconBg: Colors.white.withValues(alpha: 0.2),
          iconColor: Colors.white,
        );
      case NotifyType.info:
        return _Config(
          bg: const Color(0xFF3A9EDD),
          icon: widget.icon ?? Icons.info_rounded,
          iconBg: Colors.white.withValues(alpha: 0.2),
          iconColor: Colors.white,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cfg = _config;
    final top = MediaQuery.of(context).viewPadding.top + 12;

    return Positioned(
      top: top,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _slideAnim,
        child: FadeTransition(
          opacity: _fadeAnim,
          child: GestureDetector(
            onTap: widget.onDismiss,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: cfg.bg,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: cfg.bg.withValues(alpha: 0.45),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cfg.iconBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(cfg.icon, color: cfg.iconColor, size: 22),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (widget.title != null)
                            Text(widget.title!,
                                style: TextStyle(
                                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                          Text(widget.message,
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: widget.title != null ? 0.88 : 1.0),
                                  fontSize: 13,
                                  height: 1.3)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.close_rounded, color: Colors.white.withValues(alpha: 0.6), size: 18),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Config {
  final Color bg;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  const _Config({required this.bg, required this.icon, required this.iconBg, required this.iconColor});
}
