import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Kerangka halaman autentikasi bertema "Coklat Rajut" dengan animasi masuk
/// yang ringan (hanya Fade + Slide pada kartu utama, tanpa repaint latar).
class KnitAuthScaffold extends StatefulWidget {
  final IconData badgeIcon;
  final List<Widget> children;

  const KnitAuthScaffold({
    super.key,
    required this.badgeIcon,
    required this.children,
  });

  @override
  State<KnitAuthScaffold> createState() => _KnitAuthScaffoldState();
}

class _KnitAuthScaffoldState extends State<KnitAuthScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _fade = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(curved);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.espresso,
              AppTheme.cocoa,
              AppTheme.knitBrown,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            // Ornamen statis (tidak di-repaint saat animasi berjalan)
            Positioned(
              top: -80,
              right: -60,
              child: IgnorePointer(
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.oat.withValues(alpha: 0.09),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -70,
              child: IgnorePointer(
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.caramel.withValues(alpha: 0.14),
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 28,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 410),
                    child: RepaintBoundary(
                      child: FadeTransition(
                        opacity: _fade,
                        child: SlideTransition(
                          position: _slide,
                          child: Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: AppTheme.paper,
                              borderRadius: BorderRadius.circular(26),
                              border: Border.all(
                                color: AppTheme.oat.withValues(alpha: 0.75),
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.espresso
                                      .withValues(alpha: 0.30),
                                  blurRadius: 24,
                                  offset: const Offset(0, 14),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Center(
                                  child: Container(
                                    width: 62,
                                    height: 62,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppTheme.cocoa,
                                          AppTheme.caramel,
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color:
                                            AppTheme.oat.withValues(alpha: 0.6),
                                      ),
                                    ),
                                    child: Icon(
                                      widget.badgeIcon,
                                      color: AppTheme.paper,
                                      size: 28,
                                    ),
                                  ),
                                ),
                                ...widget.children,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol utama bertema coklat rajut dengan efek tekan ringan.
class KnitBounceButton extends StatefulWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  const KnitBounceButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  State<KnitBounceButton> createState() => _KnitBounceButtonState();
}

class _KnitBounceButtonState extends State<KnitBounceButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = !widget.isLoading && widget.onPressed != null;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: widget.isLoading ? null : widget.onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.knitBrown,
              disabledBackgroundColor:
                  AppTheme.knitBrown.withValues(alpha: 0.65),
              foregroundColor: AppTheme.paper,
              elevation: 2,
              shadowColor: AppTheme.espresso.withValues(alpha: 0.25),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              textStyle: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
            child: widget.isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(widget.label),
          ),
        ),
      ),
    );
  }
}

/// Dekorasi input bertema linen hangat & fokus coklat rajut.
InputDecoration knitInputDecoration({
  required String label,
  required String hint,
  required IconData icon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    labelStyle: const TextStyle(color: AppTheme.mutedInk),
    hintStyle: TextStyle(color: AppTheme.mutedInk.withValues(alpha: 0.65)),
    prefixIcon: Icon(icon, color: AppTheme.knitBrown),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: AppTheme.linen,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppTheme.oat, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppTheme.knitBrown, width: 1.8),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppTheme.danger),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppTheme.danger, width: 1.6),
    ),
  );
}

/// Tombol visibilitas password ringan.
class KnitVisibilityToggle extends StatelessWidget {
  final bool obscure;
  final VoidCallback onPressed;

  const KnitVisibilityToggle({
    super.key,
    required this.obscure,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      color: AppTheme.mutedInk,
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 140),
        child: Icon(
          obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          key: ValueKey(obscure),
        ),
      ),
    );
  }
}
