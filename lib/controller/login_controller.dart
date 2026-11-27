import '../model/login_model.dart';

class LoginController {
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

    // Placeholder: simulates a network request.
    // Replace this with your real authentication call later.
    await Future.delayed(const Duration(seconds: 1));

    return null;
  }
}
