class RegisterModel {
  final String username;
  final String email;
  final String password;
  final String confirmPassword;

  const RegisterModel({
    String? username,
    String? email,
    String? emailOrUsername,
    required this.password,
    required this.confirmPassword,
  }) : username = username ?? emailOrUsername ?? '',
       email = email ?? emailOrUsername ?? '';
}
