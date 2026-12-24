import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/knit_auth_shell.dart';
import '../widgets/password_strength_meter.dart';

/// Halaman Register bertema palet "Coklat Rajut" dengan validasi kombinasi
/// password kuat dan animasi masuk ringan.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _submitRegister() {
    if (_formKey.currentState!.validate()) {
      Get.find<AuthController>().register(
        emailController.text,
        passwordController.text,
        fullName: nameController.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return KnitAuthScaffold(
      badgeIcon: Icons.edit_note_rounded,
      children: [
        const SizedBox(height: 18),
        const Text(
          'Register',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppTheme.ink,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Create a new account',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: AppTheme.mutedInk,
          ),
        ),
        const SizedBox(height: 24),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: nameController,
                textInputAction: TextInputAction.next,
                style: const TextStyle(color: AppTheme.ink),
                decoration: knitInputDecoration(
                  label: 'Nama Lengkap',
                  hint: 'Masukkan nama lengkap',
                  icon: Icons.badge_outlined,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama wajib diisi'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                style: const TextStyle(color: AppTheme.ink),
                decoration: knitInputDecoration(
                  label: 'Email',
                  hint: 'name@example.com',
                  icon: Icons.email_outlined,
                ),
                validator: validateEmailField,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                style: const TextStyle(color: AppTheme.ink),
                decoration: knitInputDecoration(
                  label: 'Password',
                  hint: 'Min. 8 karakter kombinasi kuat',
                  icon: Icons.lock_outline_rounded,
                  suffixIcon: KnitVisibilityToggle(
                    obscure: _obscurePassword,
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                validator: PasswordCheckResult.validateStrong,
              ),
              const SizedBox(height: 10),
              KnitPasswordStrengthMeter(password: passwordController.text),
              const SizedBox(height: 14),
              TextFormField(
                controller: confirmPasswordController,
                obscureText: _obscureConfirm,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submitRegister(),
                style: const TextStyle(color: AppTheme.ink),
                decoration: knitInputDecoration(
                  label: 'Konfirmasi Password',
                  hint: 'Ulangi password kuat Anda',
                  icon: Icons.lock_reset_rounded,
                  suffixIcon: KnitVisibilityToggle(
                    obscure: _obscureConfirm,
                    onPressed: () {
                      setState(() => _obscureConfirm = !_obscureConfirm);
                    },
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Konfirmasi password wajib diisi';
                  }
                  if (v != passwordController.text) {
                    return 'Password tidak sama';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 22),
              Obx(
                () => KnitBounceButton(
                  label: 'Register',
                  isLoading: authController.isLoading.value,
                  onPressed: _submitRegister,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Sudah punya akun? ',
                    style: TextStyle(
                      color: AppTheme.mutedInk,
                      fontSize: 13.5,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.back(),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.knitBrown,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Sign In',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
