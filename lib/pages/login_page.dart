import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_theme.dart';
import '../controllers/auth_controller.dart';
import '../widgets/flo_mascot.dart';
import '../widgets/knit_auth_shell.dart';
import '../widgets/login_shell.dart';
import '../widgets/password_strength_meter.dart';

/// 02A — Halaman Login dengan email, password, validasi, dan Lupa Password.
/// Tampilannya: latar gradasi + gelembung dengan kartu form (lihat [LoginShell]).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    if (_formKey.currentState!.validate()) {
      Get.find<AuthController>().login(
        emailController.text,
        passwordController.text,
      );
    }
  }

  void _showForgotPasswordDialog() {
    final resetFormKey = GlobalKey<FormState>();
    final resetEmailCtrl = TextEditingController(text: emailController.text);

    Get.dialog(
      AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.lock_reset_rounded, color: AppTheme.primaryPurple),
            SizedBox(width: AppSpacing.s8),
            Expanded(child: Text('Lupa Password')),
          ],
        ),
        content: Form(
          key: resetFormKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Masukkan email terdaftar untuk menerima tautan pemulihan kata sandi.',
              ),
              const SizedBox(height: AppSpacing.s16),
              TextFormField(
                controller: resetEmailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: knitInputDecoration(
                  label: 'Email Terdaftar',
                  hint: 'nama@email.com',
                  icon: Icons.email_rounded,
                ),
                validator: validateEmailField,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (resetFormKey.currentState!.validate()) {
                final email = resetEmailCtrl.text;
                Get.back();
                Get.find<AuthController>().requestPasswordReset(email);
              }
            },
            child: const Text('Kirim Tautan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return LoginShell(
      children: [
        const Center(child: TudooLogo(size: 32)),
        const SizedBox(height: AppSpacing.s12),
        Text(
          'Login',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.s4),
        Text(
          'Sign in to your account',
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
              const SizedBox(height: AppSpacing.s16),
              TextFormField(
                controller: passwordController,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submitLogin(),
                decoration: knitInputDecoration(
                  label: 'Password',
                  hint: '••••••••',
                  icon: Icons.lock_rounded,
                  suffixIcon: KnitVisibilityToggle(
                    obscure: _obscurePassword,
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                validator: (v) => (v == null || v.length < 6)
                    ? 'Minimal 6 karakter'
                    : null,
              ),
              const SizedBox(height: AppSpacing.s8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _showForgotPasswordDialog,
                  child: const Text('Lupa Password?'),
                ),
              ),
              const SizedBox(height: AppSpacing.s12),
              Obx(
                () => KnitBounceButton(
                  label: 'Sign In',
                  isLoading: authController.isLoading.value,
                  onPressed: _submitLogin,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Belum punya akun? ',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  TextButton(
                    onPressed: () => Get.toNamed('/register'),
                    child: const Text('Register'),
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
