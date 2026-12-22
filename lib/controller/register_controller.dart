import 'package:flutter/foundation.dart';

import '../local_database/local_auth_controller.dart';
import '../model/register_model.dart';

class RegisterController extends ChangeNotifier {
  RegisterController({LocalAuthController? authController})
    : _authController = authController ?? LocalAuthController();

  final LocalAuthController _authController;

  bool _isLoading = false;
  bool _isPasswordObscured = true;
  bool _isConfirmPasswordObscured = true;

  bool get isLoading => _isLoading;
  bool get isPasswordObscured => _isPasswordObscured;
  bool get isConfirmPasswordObscured => _isConfirmPasswordObscured;

  void togglePasswordVisibility() {
    _isPasswordObscured = !_isPasswordObscured;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _isConfirmPasswordObscured = !_isConfirmPasswordObscured;
    notifyListeners();
  }

  /// Returns an error message if the input is invalid, or null if it is valid.
  String? validate(RegisterModel model) {
    if (model.username.trim().isEmpty) {
      return 'Please enter a username.';
    }
    if (model.email.trim().isEmpty) {
      return 'Please enter your email.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(model.email.trim())) {
      return 'Please enter a valid email address.';
    }
    if (model.password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    if (model.password != model.confirmPassword) {
      return 'Passwords do not match.';
    }
    return null;
  }

  /// Returns null on success, or an error message on failure.
  Future<String?> register(RegisterModel model) async {
    final validationError = validate(model);
    if (validationError != null) return validationError;

    _isLoading = true;
    notifyListeners();
    try {
      return await _authController.register(
        username: model.username,
        email: model.email,
        password: model.password,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
