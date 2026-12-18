import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../controllers/welcome_music_controller.dart';
import '../widgets/flo_mascot.dart';
import '../widgets/theme_toggle_button.dart';

/// Satu langkah perkenalan Flo.
class _FloStep {
  final FloMood mood;
  final String message;
  final String semanticLabel;

  const _FloStep({
    required this.mood,
    required this.message,
    required this.semanticLabel,
  });
}

const List<_FloStep> _steps = [
  _FloStep(
    mood: FloMood.cheering,
    message: 'Halo, aku Flo! Aku akan membantu mengatur waktu dan tugasmu.',
    semanticLabel: 'Flo menyapa dan memperkenalkan diri',
  ),
  _FloStep(
    mood: FloMood.focus,
    message:
        'Tugas kelompok jadi rapi: papan Kanban, deadline di kalender, dan pembagian tugas dalam satu tempat.',
    semanticLabel: 'Flo sedang berpikir tentang cara merapikan tugas kelompok',
  ),
  _FloStep(
    mood: FloMood.happy,
    message:
        'Selesaikan tugas, kumpulkan XP dan streak harian bareng aku. Siap mulai?',
    semanticLabel: 'Flo mengajak Anda mulai memakai TUDOO',
  ),
];

/// 01B — Welcome screen ala Duolingo: Flo menyapa lewat gelembung ucapan,
/// beberapa langkah singkat, lagu pembuka (bisa dimatikan), dan tombol Lewati.
///
/// Layar ini murni perkenalan: tidak berisi form atau tombol Login/Daftar.
/// Setelah selesai/dilewati, pengguna diarahkan ke halaman Login (yang punya
/// link Register sendiri). Hanya tampil sekali:
/// ditandai "sudah dilihat" begitu pertama kali dibuka, sehingga pembukaan
/// aplikasi berikutnya langsung ke Login (lihat `AuthController.checkSession`).
class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  late final WelcomeMusicController _music;
  int _step = 0;

  bool get _isLast => _step == _steps.length - 1;

  @override
  void initState() {
    super.initState();
    // Muncul hanya sekali: tandai langsung, bahkan kalau app ditutup di tengah.
    Get.find<AuthController>().markWelcomeSeen();

    _music = Get.put(WelcomeMusicController());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Jangan memutar suara otomatis untuk pengguna pembaca layar.
      if (MediaQuery.accessibleNavigationOf(context)) return;
      _music.play();
    });
  }

  @override
  void dispose() {
    Get.delete<WelcomeMusicController>();
    super.dispose();
  }

  void _next() {
    // Di web, autoplay diblokir sampai ada interaksi: coba lagi saat "Lanjut".
    if (_music.shouldAutoStart && !MediaQuery.accessibleNavigationOf(context)) {
      _music.play();
    }
    if (_isLast) return;
    setState(() => _step++);
  }

  void _back() {
    if (_step == 0) return;
    setState(() => _step--);
  }

  /// Selesai perkenalan: hentikan suara lalu lanjut ke halaman Login. Welcome
  /// sendiri tidak punya form/tombol login; `offAll` supaya tombol Back tidak
  /// kembali ke Welcome.
  void _finish() {
    _music.skip();
    Get.offAllNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final size = MediaQuery.sizeOf(context);
    final pad = AppBreakpoints.pagePadding(size.width);
    final mascotSize = size.height < 640 ? 130.0 : 190.0;

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Obx(() {
                final reduce = AppMotion.reduce(
                  context,
                  userPreference: auth.reduceMotion.value,
                );
                final step = _steps[_step];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Bar atas: suara, progres, lewati.
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        pad - 8 < 0 ? 0 : pad - 8,
                        AppSpacing.s8,
                        pad - 8 < 0 ? 0 : pad - 8,
                        0,
                      ),
                      child: Row(
                        children: [
                          Obx(
                            () => IconButton(
                              tooltip: _music.isPlaying.value
                                  ? 'Matikan suara'
                                  : 'Nyalakan suara',
                              onPressed: _music.toggle,
                              icon: Icon(
                                _music.isPlaying.value
                                    ? Icons.volume_up_rounded
                                    : Icons.volume_off_rounded,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s4),
                          Expanded(
                            child: _StepProgress(
                              current: _step,
                              total: _steps.length,
                              reduceMotion: reduce,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s4),
                          const ThemeToggleButton(),
                          Visibility(
                            visible: !_isLast,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: TextButton(
                              onPressed: _finish,
                              child: const Text('Lewati'),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Flo + gelembung ucapan.
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.symmetric(
                            horizontal: pad,
                            vertical: AppSpacing.s16,
                          ),
                          child: AnimatedSwitcher(
                            duration: reduce
                                ? Duration.zero
                                : const Duration(milliseconds: 260),
                            transitionBuilder: (child, animation) =>
                                FadeTransition(opacity: animation, child: child),
                            child: Column(
                              key: ValueKey<int>(_step),
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FloMascot(
                                  size: mascotSize,
                                  mood: step.mood,
                                  reduceMotion: reduce,
                                  semanticLabel: step.semanticLabel,
                                ),
                                const SizedBox(height: AppSpacing.s16),
                                _SpeechBubble(text: step.message),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Tombol aksi.
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        pad,
                        AppSpacing.s8,
                        pad,
                        AppSpacing.s24,
                      ),
                      child: ElevatedButton(
                        onPressed: _isLast ? _finish : _next,
                        child: Text(_isLast ? 'Ayo Mulai' : 'Lanjut'),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

/// Garis progres bersegmen di bar atas.
class _StepProgress extends StatelessWidget {
  final int current;
  final int total;
  final bool reduceMotion;

  const _StepProgress({
    required this.current,
    required this.total,
    required this.reduceMotion,
  });

  @override
  Widget build(BuildContext context) {
    final inactive = Theme.of(context).colorScheme.outlineVariant;

    return Semantics(
      label: 'Langkah ${current + 1} dari $total',
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: AnimatedContainer(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 250),
                  height: 8,
                  decoration: BoxDecoration(
                    color: i <= current ? AppTheme.primaryPurple : inactive,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Gelembung ucapan Flo dengan ekor kecil menunjuk ke maskot di atasnya.
class _SpeechBubble extends StatelessWidget {
  final String text;

  const _SpeechBubble({required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final side = BorderSide(color: scheme.outlineVariant, width: 1.5);

    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.s20),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.fromBorderSide(side),
              ),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
              ),
            ),
            // Ekor: kotak diputar 45°, hanya sisi atas & kiri yang berbingkai.
            Positioned(
              top: -9,
              child: Transform.rotate(
                angle: math.pi / 4,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    border: Border(top: side, left: side),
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
