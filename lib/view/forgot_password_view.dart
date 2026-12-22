import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../const/app_colors.dart';
import '../local_database/local_auth_controller.dart';
import '../model/app_info.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/primary_action_button.dart';

class ForgotPasswordView extends StatefulWidget {
  const ForgotPasswordView({super.key});

  @override
  State<ForgotPasswordView> createState() => _ForgotPasswordViewState();
}

class _ForgotPasswordViewState extends State<ForgotPasswordView> {
  final LocalAuthController _authController = LocalAuthController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isLoading = false;
  bool _isPasswordObscured = true;
  bool _isConfirmPasswordObscured = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty) {
      _showMessage('Please enter your email.');
      return;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _showMessage('Please enter a valid email address.');
      return;
    }
    if (password.length < 6) {
      _showMessage('Password must be at least 6 characters.');
      return;
    }
    if (password != _confirmPasswordController.text) {
      _showMessage('Passwords do not match.');
      return;
    }

    setState(() => _isLoading = true);
    String? error;
    try {
      error = await _authController.resetPassword(
        email: email,
        newPassword: password,
      );
    } on PlatformException catch (exception) {
      error =
          'Local password reset failed: ${exception.message ?? exception.code}';
    } on FormatException catch (exception) {
      error = 'Local account data is invalid: ${exception.message}';
    } on StateError catch (exception) {
      error = exception.message.toString();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }

    if (!mounted) return;
    if (error != null) {
      _showMessage(error);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password updated. You can now sign in.')),
    );
    Navigator.of(context).pop();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.headerOrange,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: Stack(
                children: [
                  Align(
                    alignment: const Alignment(0, -0.1),
                    child: Image.asset(
                      AppInfo.loginPath,
                      width: 250,
                      height: 250,
                      fit: BoxFit.contain,
                      semanticLabel: '${AppInfo.name} logo',
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 4,
                    child: IconButton(
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 28,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Forgot Password?',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Enter your account email and choose a new password.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.hintGrey,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 20),
                          AuthTextField(
                            controller: _emailController,
                            hint: 'Enter your email',
                            icon: Icons.mail_outline,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 14),
                          AuthTextField(
                            controller: _passwordController,
                            hint: 'Enter your new password',
                            icon: Icons.lock_outline,
                            obscureText: _isPasswordObscured,
                            suffix: IconButton(
                              tooltip: _isPasswordObscured
                                  ? 'Show password'
                                  : 'Hide password',
                              icon: Icon(
                                _isPasswordObscured
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.hintGrey,
                              ),
                              onPressed: () => setState(
                                () =>
                                    _isPasswordObscured = !_isPasswordObscured,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          AuthTextField(
                            controller: _confirmPasswordController,
                            hint: 'Confirm your new password',
                            icon: Icons.lock_outline,
                            obscureText: _isConfirmPasswordObscured,
                            suffix: IconButton(
                              tooltip: _isConfirmPasswordObscured
                                  ? 'Show password confirmation'
                                  : 'Hide password confirmation',
                              icon: Icon(
                                _isConfirmPasswordObscured
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                color: AppColors.hintGrey,
                              ),
                              onPressed: () => setState(
                                () => _isConfirmPasswordObscured =
                                    !_isConfirmPasswordObscured,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          PrimaryActionButton(
                            label: 'RESET PASSWORD',
                            isLoading: _isLoading,
                            onPressed: _resetPassword,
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
    );
  }
}
