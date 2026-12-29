import 'package:flutter/material.dart';
import '../theme/trashwise_theme.dart';
import '../services/dummy_auth.dart';
import '../services/app_language.dart';
import '../widgets/background.dart';
import '../widgets/glass_card.dart';
import '../widgets/auth_field.dart';
import '../widgets/gradient_button.dart';
import 'login_page.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();

  bool hidePassword = true;
  bool agree = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: TText(message)),
    );
  }

  Future<void> register() async {
    if (nameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty ||
        phoneController.text.trim().isEmpty) {
      showMessage(tr(context, 'Semua kolom wajib diisi.', 'All fields are required.'));
      return;
    }

    final email = emailController.text.trim();

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
        .hasMatch(email)) {
      showMessage(tr(context, 'Format email belum valid.', 'Please enter a valid email address.'));
      return;
    }

    if (passwordController.text.length < 8) {
      showMessage(tr(context, 'Password minimal 8 karakter.', 'Password must contain at least 8 characters.'));
      return;
    }

    if (!agree) {
      showMessage(
        tr(context, 'Setujui syarat dan ketentuan dahulu.', 'Please agree to the terms and conditions.'),
      );
      return;
    }

    final error = await DummyAuth.register(
      name: nameController.text,
      email: email,
      password: passwordController.text,
      phone: phoneController.text,
    );

    if (!mounted) return;
    if (error != null) {
      showMessage(error == 'Email sudah terdaftar.'
          ? tr(context, error, 'Email is already registered.') : error);
      return;
    }

    showMessage(tr(context, 'Pendaftaran berhasil! Silakan login.', 'Registration successful! Please log in.'));

    Future.delayed(
      const Duration(milliseconds: 700),
      () {
        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const LoginPage(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: buildTrashWiseTheme(Brightness.dark),
      child: Scaffold(
      body: Background(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 390,
              ),
              child: GlassCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TText(
                      tr(context, 'Buat Akun di', 'Create an Account on'),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const TText(
                      'TrashWise',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1677FF),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TText(
                      tr(context, 'Silakan isi form berikut untuk '
                      'bergabung dengan TrashWise.',
                      'Fill out the form to join TrashWise.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    AuthField(
                      controller: nameController,
                      hint: tr(context, 'Nama lengkap', 'Full name'),
                      icon: Icons.person_outline,
                    ),
                    const SizedBox(height: 11),
                    AuthField(
                      controller: emailController,
                      hint: 'Email',
                      icon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 11),
                    AuthField(
                      controller: passwordController,
                      hint: 'Password',
                      icon: Icons.lock_outline,
                      obscureText: hidePassword,
                      suffix: IconButton(
                        onPressed: () {
                          setState(() {
                            hidePassword = !hidePassword;
                          });
                        },
                        icon: Icon(
                          hidePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 11),
                    AuthField(
                      controller: phoneController,
                      hint: tr(context, 'No. HP', 'Phone number'),
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 10),
                    CheckboxListTile(
                      value: agree,
                      onChanged: (value) {
                        setState(() {
                          agree = value ?? false;
                        });
                      },
                      contentPadding: EdgeInsets.zero,
                      controlAffinity:
                          ListTileControlAffinity.leading,
                      title: TText(
                        tr(context, 'Saya menyetujui Syarat dan Ketentuan '
                        'serta Kebijakan Privasi.',
                        'I agree to the Terms and Conditions and Privacy Policy.'),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    GradientButton(
                      label: tr(context, 'Daftar', 'Sign Up'),
                      onPressed: register,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginPage(),
                          ),
                        );
                      },
                      child: TText(
                        tr(context, 'Sudah punya akun? Masuk', 'Already have an account? Sign In'),
                        style: TextStyle(
                          color: Color(0xFF1677FF),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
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