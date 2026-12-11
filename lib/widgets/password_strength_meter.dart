import 'dart:math';

import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Validasi format email yang mewajibkan karakter `@` dan domain valid.
String? validateEmailField(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Email wajib diisi';
  final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  if (!emailRegex.hasMatch(text)) {
    return 'Email harus menggunakan @ dan domain yang valid';
  }
  return null;
}

/// Hasil evaluasi kekuatan password kombinasi (huruf besar, kecil, angka, simbol, min 8 karakter).
class PasswordCheckResult {
  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasDigit;
  final bool hasSpecial;

  const PasswordCheckResult({
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasDigit,
    required this.hasSpecial,
  });

  factory PasswordCheckResult.evaluate(String password) {
    return PasswordCheckResult(
      hasMinLength: password.length >= 8,
      hasUppercase: RegExp(r'[A-Z]').hasMatch(password),
      hasLowercase: RegExp(r'[a-z]').hasMatch(password),
      hasDigit: RegExp(r'[0-9]').hasMatch(password),
      hasSpecial: RegExp(r'''[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`']''')
          .hasMatch(password),
    );
  }

  int get passedCount => [
        hasMinLength,
        hasUppercase,
        hasLowercase,
        hasDigit,
        hasSpecial,
      ].where((e) => e).length;

  bool get isStrong => passedCount == 5;

  double get progress => passedCount / 5;

  Color get color {
    if (passedCount <= 2) return AppTheme.danger;
    if (passedCount <= 4) return AppTheme.warning;
    return AppTheme.success;
  }

  static String? validateStrong(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password wajib diisi';
    final check = PasswordCheckResult.evaluate(text);
    if (!check.hasMinLength) return 'Minimal 8 karakter';
    if (!check.isStrong) {
      return 'Harus kombinasi huruf besar, kecil, angka, & simbol';
    }
    return null;
  }

  /// Menghasilkan password acak 12 karakter yang memenuhi seluruh kriteria kuat.
  static String generateStrongPassword() {
    const upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const lower = 'abcdefghijkmnopqrstuvwxyz';
    const digits = '23456789';
    const specials = '!@#\$%&*?';
    const all = '$upper$lower$digits$specials';

    final rand = Random.secure();
    final chars = <String>[
      upper[rand.nextInt(upper.length)],
      lower[rand.nextInt(lower.length)],
      digits[rand.nextInt(digits.length)],
      specials[rand.nextInt(specials.length)],
      ...List.generate(8, (_) => all[rand.nextInt(all.length)]),
    ];
    chars.shuffle(rand);
    return chars.join();
  }
}

/// Indikator kekuatan password berupa bar saja (tanpa teks).
class KnitPasswordStrengthMeter extends StatelessWidget {
  final String password;

  const KnitPasswordStrengthMeter({super.key, required this.password});

  @override
  Widget build(BuildContext context) {
    final result = PasswordCheckResult.evaluate(password);
    final activeColor = password.isEmpty ? AppTheme.oat : result.color;

    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(
        value: result.progress,
        minHeight: 7,
        backgroundColor: AppTheme.oat.withValues(alpha: 0.45),
        valueColor: AlwaysStoppedAnimation<Color>(activeColor),
      ),
    );
  }
}
