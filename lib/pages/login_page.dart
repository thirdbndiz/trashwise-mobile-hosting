import '../services/activity_history.dart';
import 'package:flutter/material.dart';
import '../theme/trashwise_theme.dart';
import '../services/dummy_auth.dart';
import '../services/app_language.dart';
import '../widgets/background.dart';
import '../widgets/glass_card.dart';
import '../widgets/auth_field.dart';
import '../widgets/gradient_button.dart';
import 'signup_page.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool hidePassword = true;
  bool remember = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: TText(message)),
    );
  }

  bool _loadingHistory = false;

  Future<void> login() async {
    if (_loadingHistory) return;
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      showMessage(tr(context, 'Email dan password wajib diisi.', 'Email and password are required.'));
      return;
    }

    _loadingHistory = true;
    DummyUser? user;
    try {
      user = await DummyAuth.login(email: emailController.text, password: passwordController.text);
      if (user == null) throw Exception('Login gagal');
      await HistoryCubit.instance.load(user.localHistoryEmail);
    } catch (e) {
      if (mounted) showMessage(e.toString());
      return;
    } finally { _loadingHistory = false; }
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(user: user!),
      ),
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
                      tr(context, 'Masuk ke', 'Sign in to'),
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
                      tr(context, 'Halo, TrashMate!\n'
                      'Silakan masuk ke akun Anda.',
                      'Hello, TrashMate!\nSign in to your account.'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        height: 1.5,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 24),
                    AuthField(
                      controller: emailController,
                      hint: 'Email',
                      icon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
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
                    Row(
                      children: [
                        Checkbox(
                          value: remember,
                          onChanged: (value) {
                            setState(() {
                              remember = value ?? false;
                            });
                          },
                        ),
                        Expanded(
                          child: TText(
                            tr(context, 'Ingat saya', 'Remember me'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            showMessage(
                              tr(context, 'Fitur lupa password belum tersedia.', 'Password recovery is not yet available.'),
                            );
                          },
                          child: TText(
                            tr(context, 'Lupa password?', 'Forgot password?'),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    GradientButton(
                      label: tr(context, 'Masuk', 'Sign In'),
                      onPressed: login,
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SignUpPage(),
                          ),
                        );
                      },
                      child: TText(
                        tr(context, 'Belum punya akun? Daftar', 'No account? Sign Up'),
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