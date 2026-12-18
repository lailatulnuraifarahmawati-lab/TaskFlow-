import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Badge status/informasi dengan kontras WCAG 2.2 AA dan sudut lembut.
class TudooBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;

  const TudooBadge({
    super.key,
    required this.label,
    this.icon,
    this.backgroundColor = AppTheme.softLavender,
    this.foregroundColor = AppTheme.darkPurple,
  });

  factory TudooBadge.xp(String label) => TudooBadge(
        label: label,
        icon: Icons.star_rounded,
        backgroundColor: AppTheme.xpGold,
        foregroundColor: AppTheme.text,
      );

  factory TudooBadge.success(String label, {IconData? icon}) => TudooBadge(
        label: label,
        icon: icon,
        backgroundColor: AppTheme.success.withValues(alpha: 0.2),
        foregroundColor: AppTheme.successInk,
      );

  factory TudooBadge.danger(String label, {IconData? icon}) => TudooBadge(
        label: label,
        icon: icon,
        backgroundColor: AppTheme.danger.withValues(alpha: 0.2),
        foregroundColor: AppTheme.dangerInk,
      );

  factory TudooBadge.info(String label, {IconData? icon}) => TudooBadge(
        label: label,
        icon: icon,
        backgroundColor: AppTheme.info.withValues(alpha: 0.2),
        foregroundColor: AppTheme.infoInk,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s12,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foregroundColor),
            const SizedBox(width: AppSpacing.s4),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: foregroundColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu standar TUDOO beradius 20 px dengan border halus.
class TudooCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final VoidCallback? onTap;

  const TudooCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.s16),
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      side: BorderSide(color: scheme.outlineVariant),
    );
    final content = Padding(padding: padding, child: child);

    return Material(
      color: color ?? scheme.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(
              customBorder: shape,
              onTap: onTap,
              child: content,
            ),
    );
  }
}

/// Header bagian konten dengan judul dan aksi opsional.
class TudooSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const TudooSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.s4),
                Text(
                  subtitle!,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
