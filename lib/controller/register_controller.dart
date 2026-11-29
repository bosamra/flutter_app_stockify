import '../model/register_model.dart';

class RegisterController {
  /// Returns an error message if the input is invalid, or null if it is valid.
  String? validate(RegisterModel model) {
    if (model.emailOrUsername.trim().isEmpty) {
      return 'Please enter your email or username.';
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

    // Placeholder: replace with your real registration call later.
    await Future.delayed(const Duration(seconds: 1));

    return null;
  }
}
