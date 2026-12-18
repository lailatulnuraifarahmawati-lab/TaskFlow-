import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import 'flo_mascot.dart';

/// Kerangka halaman autentikasi TUDOO dengan dukungan responsif dan Reduce Motion.
class KnitAuthScaffold extends StatefulWidget {
  final IconData badgeIcon;
  final List<Widget> children;
  final bool showFlo;

  const KnitAuthScaffold({
    super.key,
    required this.badgeIcon,
    required this.children,
    this.showFlo = false,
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
      duration: const Duration(milliseconds: 280),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    );
    _fade = curved;
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.03),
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
    final reduceMotion = AppMotion.reduce(context);
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPad =
        AppBreakpoints.isCompactMobile(width) ? AppSpacing.s12 : AppSpacing.s24;
    final cardPad =
        AppBreakpoints.isCompactMobile(width) ? AppSpacing.s20 : AppSpacing.s24;

    final cardContent = Container(
      padding: EdgeInsets.all(cardPad),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.modal),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryPurple.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: widget.showFlo
                ? FloMascot(size: 88, reduceMotion: reduceMotion)
                : Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppTheme.primaryPurple, AppTheme.darkPurple],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                    child: Icon(
                      widget.badgeIcon,
                      color: AppTheme.white,
                      size: 30,
                    ),
                  ),
          ),
          ...widget.children,
        ],
      ),
    );

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.background,
              AppTheme.softLavender,
              AppTheme.background,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPad,
                vertical: AppSpacing.s24,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: reduceMotion
                    ? cardContent
                    : FadeTransition(
                        opacity: _fade,
                        child: SlideTransition(
                          position: _slide,
                          child: cardContent,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol utama TUDOO dengan sudut 12 px, min target sentuh 48 px, dan state hover/pressed.
class KnitBounceButton extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppTheme.white,
                ),
              )
            : Text(label),
      ),
    );
  }
}

/// Dekorasi input TUDOO (radius 14 px, border #E8E4F0, ikon rounded).
InputDecoration knitInputDecoration({
  required String label,
  required String hint,
  required IconData icon,
  Widget? suffixIcon,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon, color: AppTheme.primaryPurple),
    suffixIcon: suffixIcon,
  );
}

/// Tombol visibilitas password dengan ukuran sentuh minimal 44×44 pt & label aksesibilitas.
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
      tooltip: obscure ? 'Tampilkan password' : 'Sembunyikan password',
      onPressed: onPressed,
      color: AppTheme.mutedText,
      icon: Icon(
        obscure ? Icons.visibility_rounded : Icons.visibility_off_rounded,
      ),
    );
  }
}
