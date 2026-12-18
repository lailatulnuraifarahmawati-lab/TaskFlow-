import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

/// Mengatur lagu pembuka di halaman Welcome.
///
/// Lagu bisa dilewati ([skip]) dan diputar lagi ([play]). Otomatis berhenti saat
/// aplikasi masuk background dan saat controller dihapus (halaman ditutup).
class WelcomeMusicController extends GetxController
    with WidgetsBindingObserver {
  /// Path relatif terhadap folder `assets/` (lihat pubspec.yaml).
  static const String _asset = 'audio/lagu_welcome.mp3';

  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _stateSub;

  /// `true` selama lagu sedang diputar.
  final isPlaying = false.obs;

  bool _everPlayed = false;
  bool _stoppedByUser = false;

  /// `true` kalau lagu belum pernah benar-benar berbunyi dan belum dimatikan
  /// pengguna (mis. autoplay diblokir browser). Dipakai untuk mencoba lagi
  /// saat pengguna berinteraksi.
  bool get shouldAutoStart => !_everPlayed && !_stoppedByUser;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _stateSub = _player.onPlayerStateChanged.listen((state) {
      isPlaying.value = state == PlayerState.playing;
      if (state == PlayerState.playing) _everPlayed = true;
    });
  }

  /// Putar lagu dari awal. Di web, browser bisa memblokir autoplay sebelum ada
  /// interaksi pengguna; kalau itu terjadi tombol "Putar lagu" tetap bisa dipakai.
  Future<void> play() async {
    _stoppedByUser = false;
    try {
      await _player.setReleaseMode(ReleaseMode.stop);
      await _player.stop();
      await _player.play(AssetSource(_asset));
    } catch (_) {
      isPlaying.value = false;
    }
  }

  /// Lewati / hentikan lagu.
  Future<void> skip() async {
    _stoppedByUser = true;
    try {
      await _player.stop();
    } catch (_) {
      // abaikan: yang penting UI kembali ke state berhenti.
    }
    isPlaying.value = false;
  }

  Future<void> toggle() => isPlaying.value ? skip() : play();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      skip();
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _stateSub?.cancel();
    _player.dispose();
    super.onClose();
  }
}
