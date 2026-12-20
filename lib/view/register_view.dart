import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller/register_controller.dart';
import '../model/app_info.dart';
import '../model/register_model.dart';
import '../const/app_colors.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/primary_action_button.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final RegisterController _controller = RegisterController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _onRegisterPressed() async {
    String? error;
    try {
      error = await _controller.register(
        RegisterModel(
          username: _usernameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          confirmPassword: _confirmController.text,
        ),
      );
    } on PlatformException catch (exception) {
      error =
          'Local registration failed: ${exception.message ?? exception.code}';
    } on FormatException catch (exception) {
      error = 'Local account data is invalid: ${exception.message}';
    } on StateError catch (exception) {
      error = exception.message.toString();
    }

    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    // Registration succeeded: go back to the login screen.
    Navigator.of(context).pop();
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
                              'Sign Up',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            const SizedBox(height: 24),

                            AuthTextField(
                              controller: _usernameController,
                              hint: 'Enter your username',
                              icon: Icons.person_outline,
                            ),
                            const SizedBox(height: 14),

                            AuthTextField(
                              controller: _emailController,
                              hint: 'Enter your email',
                              icon: Icons.mail_outline,
                              keyboardType: TextInputType.emailAddress,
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
                                  color: AppColors.hintGrey,
                                ),
                                onPressed: _controller.togglePasswordVisibility,
                              ),
                            ),
                            const SizedBox(height: 14),

                            AuthTextField(
                              controller: _confirmController,
                              hint: 'Confirm Your password',
                              icon: Icons.lock_outline,
                              obscureText:
                                  _controller.isConfirmPasswordObscured,
                              suffix: IconButton(
                                icon: Icon(
                                  _controller.isConfirmPasswordObscured
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: AppColors.hintGrey,
                                ),
                                onPressed:
                                    _controller.toggleConfirmPasswordVisibility,
                              ),
                            ),
                            const SizedBox(height: 20),

                            PrimaryActionButton(
                              label: 'REGISTER',
                              isLoading: _controller.isLoading,
                              onPressed: _onRegisterPressed,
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
}
