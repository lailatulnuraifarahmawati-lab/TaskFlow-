import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/flo_mascot.dart';
import '../widgets/knit_auth_shell.dart';
import '../widgets/password_strength_meter.dart';

/// 02B — Halaman Register TUDOO dengan validasi password kuat.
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
      badgeIcon: Icons.person_add_rounded,
      children: [
        const SizedBox(height: AppSpacing.s12),
        const Center(child: TudooLogo(size: 32)),
        const SizedBox(height: AppSpacing.s12),
        Text(
          'Register',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(
          'Create a new account',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.s24),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: nameController,
                textInputAction: TextInputAction.next,
                decoration: knitInputDecoration(
                  label: 'Nama Lengkap',
                  hint: 'Masukkan nama lengkap',
                  icon: Icons.badge_rounded,
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Nama wajib diisi'
                    : null,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: knitInputDecoration(
                  label: 'Email',
                  hint: 'name@example.com',
                  icon: Icons.email_rounded,
                ),
                validator: validateEmailField,
              ),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: knitInputDecoration(
                  label: 'Password',
                  hint: 'Min. 8 karakter kombinasi kuat',
                  icon: Icons.lock_rounded,
                  suffixIcon: KnitVisibilityToggle(
                    obscure: _obscurePassword,
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                validator: PasswordCheckResult.validateStrong,
              ),
              const SizedBox(height: AppSpacing.s8),
              KnitPasswordStrengthMeter(password: passwordController.text),
              const SizedBox(height: AppSpacing.s12),
              TextFormField(
                controller: confirmPasswordController,
                obscureText: _obscureConfirm,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submitRegister(),
                decoration: knitInputDecoration(
                  label: 'Konfirmasi Password',
                  hint: 'Ulangi password kuat Anda',
                  icon: Icons.verified_user_rounded,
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
              const SizedBox(height: AppSpacing.s20),
              Obx(
                () => KnitBounceButton(
                  label: 'Register',
                  isLoading: authController.isLoading.value,
                  onPressed: _submitRegister,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Sudah punya akun? ',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  TextButton(
                    onPressed: () => Get.offNamed('/login'),
                    child: const Text('Sign In'),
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
