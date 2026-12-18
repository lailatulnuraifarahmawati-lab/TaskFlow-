import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Ekspresi maskot. Dipetakan ke animasi axolotl:
/// - [happy]    -> Idle (berdiri santai, dipakai di Splash & Login)
/// - [cheering] -> Happy (loncat girang, dipakai di Welcome, Dashboard, Rewards)
/// - [focus]    -> Thinking (mikir, tanda tanya)
enum FloMood { happy, cheering, focus }

/// Maskot resmi TUDOO bernama **Flo**: si axolotl.
///
/// API sengaja dibiarkan sama seperti maskot lama (nama kelas, parameter, dan
/// ukuran kotak persegi) supaya seluruh layout di halaman lain tidak berubah.
/// Mendukung Reduce Motion (tampil gambar statis) & aksesibilitas.
///
/// Seni axolotl: LUCCO-2912 (lisensi pack mengizinkan pemakaian di aplikasi).
class FloMascot extends StatelessWidget {
  final double size;
  final FloMood mood;
  final bool reduceMotion;
  final String semanticLabel;

  const FloMascot({
    super.key,
    this.size = 112,
    this.mood = FloMood.happy,
    this.reduceMotion = false,
    this.semanticLabel = 'Flo, maskot axolotl TUDOO',
  });

  static const String _dir = 'assets/mascot/axolotl_';

  /// Pergeseran horizontal (fraksi dari ukuran) agar axolotl tampak di tengah.
  static const double _centerShift = 0.065;

  String get _name {
    switch (mood) {
      case FloMood.happy:
        return 'idle';
      case FloMood.cheering:
        return 'happy';
      case FloMood.focus:
        return 'thinking';
    }
  }

  @override
  Widget build(BuildContext context) {
    final shouldReduce = AppMotion.reduce(
      context,
      userPreference: reduceMotion,
    );

    final staticAsset = '$_dir${_name}_static.png';
    final asset = shouldReduce ? staticAsset : '$_dir$_name.webp';

    return Semantics(
      label: semanticLabel,
      image: true,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Soft Lavender halo (sama seperti maskot sebelumnya).
            Container(
              width: size * 0.88,
              height: size * 0.88,
              decoration: const BoxDecoration(
                color: AppTheme.softLavender,
                shape: BoxShape.circle,
              ),
            ),
            // Sprite axolotl tidak simetris (ekornya di kanan), jadi badan &
            // kepalanya tampak condong ke kiri. Digeser sedikit ke kanan supaya
            // pas di tengah lingkaran halo.
            Transform.translate(
              offset: Offset(size * _centerShift, 0),
              child: Image.asset(
                asset,
                width: size,
                height: size,
                fit: BoxFit.contain,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
                // Kalau animasi gagal dimuat di suatu platform, tampilkan gambar statis.
                errorBuilder: (context, error, stackTrace) => Image.asset(
                  staticAsset,
                  width: size,
                  height: size,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Logo badge TUDOO bergaya rounded ungu.
class TudooLogo extends StatelessWidget {
  final double size;
  final bool showLabel;

  const TudooLogo({
    super.key,
    this.size = 40,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.primaryPurple, AppTheme.darkPurple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(size * 0.3),
          ),
          child: Icon(
            Icons.check_circle_rounded,
            color: AppTheme.white,
            size: size * 0.58,
            semanticLabel: 'Logo TUDOO',
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: AppSpacing.s8),
          Flexible(
            child: Text(
              'TUDOO',
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Pilihan preset avatar profil pengguna.
class TudooAvatarOption {
  final String id;
  final String label;
  final IconData icon;
  final Color color;

  const TudooAvatarOption({
    required this.id,
    required this.label,
    required this.icon,
    required this.color,
  });
}

const List<TudooAvatarOption> tudooAvatarOptions = [
  TudooAvatarOption(
    id: 'flo',
    label: 'Flo Buddy',
    icon: Icons.face_retouching_natural_rounded,
    color: AppTheme.primaryPurple,
  ),
  TudooAvatarOption(
    id: 'rocket',
    label: 'Roket',
    icon: Icons.rocket_launch_rounded,
    color: AppTheme.darkPurple,
  ),
  TudooAvatarOption(
    id: 'star',
    label: 'Bintang XP',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFFD99300),
  ),
  TudooAvatarOption(
    id: 'bolt',
    label: 'Kilat',
    icon: Icons.bolt_rounded,
    color: AppTheme.infoInk,
  ),
  TudooAvatarOption(
    id: 'leaf',
    label: 'Tumbuh',
    icon: Icons.eco_rounded,
    color: AppTheme.successInk,
  ),
  TudooAvatarOption(
    id: 'heart',
    label: 'Kolaborasi',
    icon: Icons.favorite_rounded,
    color: AppTheme.dangerInk,
  ),
];

TudooAvatarOption findAvatarOption(String id) {
  for (final opt in tudooAvatarOptions) {
    if (opt.id == id) return opt;
  }
  return tudooAvatarOptions.first;
}

/// Avatar pengguna konsisten berdasarkan `avatarId` & nama.
class TudooUserAvatar extends StatelessWidget {
  final String avatarId;
  final String fullName;
  final double radius;

  const TudooUserAvatar({
    super.key,
    required this.avatarId,
    required this.fullName,
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) {
    final option = findAvatarOption(avatarId);
    return Semantics(
      label: 'Avatar $fullName (${option.label})',
      child: CircleAvatar(
        radius: radius,
        backgroundColor: option.color.withValues(alpha: 0.14),
        child: Icon(
          option.icon,
          color: option.color,
          size: radius * 1.1,
        ),
      ),
    );
  }
}
