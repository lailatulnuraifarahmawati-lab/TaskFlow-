import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import 'theme_toggle_button.dart';

/// Kerangka halaman Login: latar gradasi lembut dengan gelembung dan satu kartu
/// form di tengah. Tidak ada maskot di sini (Flo/axolotl hanya tampil di
/// Welcome). Tata letak sama di desktop & HP dan mendukung tema terang/gelap,
/// dengan tombol ganti tema di pojok kanan atas.
class LoginShell extends StatelessWidget {
  /// Isi kartu login (logo, judul, form, dst).
  final List<Widget> children;

  const LoginShell({super.key, required this.children});

  static const double _maxCardWidth = 440;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduceMotion = AppMotion.reduce(context);
    final screenWidth = MediaQuery.sizeOf(context).width;

    final horizontalPad = AppBreakpoints.isCompactMobile(screenWidth)
        ? AppSpacing.s12
        : AppSpacing.s24;
    final cardPad = AppBreakpoints.isCompactMobile(screenWidth)
        ? AppSpacing.s20
        : AppSpacing.s24;

    final card = Container(
      constraints: const BoxConstraints(maxWidth: _maxCardWidth),
      padding: EdgeInsets.all(cardPad),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.modal),
        border: Border.all(color: scheme.outlineVariant, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPurple.withValues(alpha: 0.16),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [
                    AppTheme.darkBg,
                    Color(0xFF221B3A),
                    Color(0xFF2E2350),
                  ]
                : const [
                    Color(0xFFFFE6EE),
                    AppTheme.softLavender,
                    Color(0xFFD9CEFA),
                  ],
          ),
        ),
        child: CustomPaint(
          painter: _BubblesPainter(
            fill: isDark
                ? AppTheme.lavender.withValues(alpha: 0.10)
                : Colors.white.withValues(alpha: 0.45),
            stroke: isDark
                ? AppTheme.lavender.withValues(alpha: 0.22)
                : Colors.white.withValues(alpha: 0.85),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: horizontalPad,
                      vertical: AppSpacing.s24,
                    ),
                    child: reduceMotion
                        ? card
                        : TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 380),
                            curve: Curves.easeOutCubic,
                            builder: (context, t, child) => Opacity(
                              opacity: t,
                              child: Transform.translate(
                                offset: Offset(0, (1 - t) * 16),
                                child: child,
                              ),
                            ),
                            child: card,
                          ),
                  ),
                ),
                const Positioned(
                  top: AppSpacing.s4,
                  right: AppSpacing.s4,
                  child: ThemeToggleButton(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble {
  final double dx; // posisi horizontal (0..1 dari lebar)
  final double dy; // posisi vertikal (0..1 dari tinggi)
  final double radius;

  const _Bubble(this.dx, this.dy, this.radius);
}

/// Gelembung dekoratif di latar belakang.
class _BubblesPainter extends CustomPainter {
  final Color fill;
  final Color stroke;

  const _BubblesPainter({required this.fill, required this.stroke});

  static const List<_Bubble> _bubbles = [
    _Bubble(0.10, 0.08, 34),
    _Bubble(0.88, 0.14, 22),
    _Bubble(0.78, 0.30, 46),
    _Bubble(0.06, 0.38, 20),
    _Bubble(0.92, 0.55, 28),
    _Bubble(0.14, 0.66, 40),
    _Bubble(0.70, 0.80, 18),
    _Bubble(0.30, 0.90, 30),
    _Bubble(0.94, 0.92, 38),
    _Bubble(0.50, 0.04, 14),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()..color = fill;
    final strokePaint = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    for (final b in _bubbles) {
      final center = Offset(size.width * b.dx, size.height * b.dy);
      canvas.drawCircle(center, b.radius, fillPaint);
      canvas.drawCircle(center, b.radius, strokePaint);
    }
  }

  @override
  bool shouldRepaint(_BubblesPainter old) =>
      old.fill != fill || old.stroke != stroke;
}
