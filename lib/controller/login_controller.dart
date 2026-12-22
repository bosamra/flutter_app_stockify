import 'package:flutter/foundation.dart';

import '../local_database/local_auth_controller.dart';
import '../model/login_model.dart';

class LoginController extends ChangeNotifier {
  LoginController({LocalAuthController? authController})
    : _authController = authController ?? LocalAuthController();

  final LocalAuthController _authController;

  bool _isLoading = false;
  bool _isPasswordObscured = true;

  bool get isLoading => _isLoading;
  bool get isPasswordObscured => _isPasswordObscured;

  void togglePasswordVisibility() {
    _isPasswordObscured = !_isPasswordObscured;
    notifyListeners();
  }

  /// Returns an error message if the input is invalid, or null if it is valid.
  String? validate(LoginModel model) {
    if (model.emailOrUsername.trim().isEmpty) {
      return 'Please enter your email or username.';
    }
    if (model.password.isEmpty) {
      return 'Please enter your password.';
    }
    if (model.password.length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }

  /// Returns null on success, or an error message on failure.
  Future<String?> login(LoginModel model) async {
    final validationError = validate(model);
    if (validationError != null) return validationError;

    _isLoading = true;
    notifyListeners();

    try {
      return await _authController.login(
        emailOrUsername: model.emailOrUsername,
        password: model.password,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
