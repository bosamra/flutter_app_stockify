import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../const/app_colors.dart';
import '../controller/login_controller.dart';
import '../model/app_info.dart';
import '../model/login_model.dart';
import 'home_view.dart';
import 'forgot_password_view.dart';
import 'register_view.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/primary_action_button.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final LoginController _controller = LoginController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onLoginPressed() async {
    String? error;
    try {
      error = await _controller.login(
        LoginModel(
          emailOrUsername: _emailController.text,
          password: _passwordController.text,
        ),
      );
    } on PlatformException catch (exception) {
      error = 'Local sign in failed: ${exception.message ?? exception.code}';
    } on FormatException catch (exception) {
      error = 'Local account data is invalid: ${exception.message}';
    } on StateError catch (exception) {
      error = exception.message.toString();
    }

    if (!mounted) return;

    if (error != null) {
      _showMessage(error);
      return;
    }

    final navigator = Navigator.of(context);
    navigator.pushReplacement(
      MaterialPageRoute(
        builder: (_) => HomeView(
          onSignOut: () {
            navigator.pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginView()),
              (_) => false,
            );
          },
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showLocalOnlyNotice() {
    _showMessage('Social sign-in requires a server configuration.');
  }

  void _openForgotPassword() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ForgotPasswordView()));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Scaffold(
        backgroundColor: AppColors.headerOrange,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: Align(
                  alignment: const Alignment(0, -0.1),
                  child: Image.asset(
                    AppInfo.loginPath,
                    width: 250,
                    height: 250,
                    fit: BoxFit.contain,
                    semanticLabel: '${AppInfo.name} logo',
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 32,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Login',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 24),

                            AuthTextField(
                              controller: _emailController,
                              hint: 'Enter your email or username',
                              icon: Icons.mail_outline,
                            ),
                            const SizedBox(height: 14),

                            AuthTextField(
                              controller: _passwordController,
                              hint: 'Enter your password',
                              icon: Icons.lock_outline,
                              obscureText: _controller.isPasswordObscured,
                              suffix: IconButton(
                                icon: Icon(
                                  _controller.isPasswordObscured
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppColors.borderGrey,
                                ),
                                onPressed: _controller.togglePasswordVisibility,
                              ),
                            ),

                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _openForgotPassword,
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: const Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: AppColors.linkTeal,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 18),

                            PrimaryActionButton(
                              label: 'LOGIN',
                              isLoading: _controller.isLoading,
                              onPressed: _onLoginPressed,
                            ),
                            const SizedBox(height: 24),

                            const Row(
                              children: [
                                Expanded(
                                  child: Divider(color: AppColors.borderGrey),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    'SIGN IN',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.hintGrey,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: AppColors.borderGrey),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            _buildSocialButton(
                              label: 'Continue with Google',
                              iconPath: AppInfo.googleIconPath,
                              onPressed: _showLocalOnlyNotice,
                            ),
                            const SizedBox(height: 10),

                            _buildSocialButton(
                              label: 'Continue with Facebook',
                              iconPath: AppInfo.facebookIconPath,
                              onPressed: _showLocalOnlyNotice,
                            ),
                            const SizedBox(height: 8),

                            Center(
                              child: TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => const RegisterView(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  "Don't have an account? Sign up",
                                  style: TextStyle(
                                    color: AppColors.linkTeal,
                                    fontSize: 13,
                                  ),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSocialButton({
    required String label,
    required String iconPath,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryDark,
          side: const BorderSide(color: AppColors.borderGrey),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              iconPath,
              width: 20,
              height: 20,
              fit: BoxFit.contain,
              semanticLabel: label,
              errorBuilder: (context, error, stackTrace) =>
                  const SizedBox(width: 20, height: 20),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
