class RegisterModel {
  final String emailOrUsername;
  final String password;
  final String confirmPassword;

  const RegisterModel({
    required this.emailOrUsername,
    required this.password,
    required this.confirmPassword,
  });
}
