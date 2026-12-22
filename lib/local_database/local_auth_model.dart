import '../model/notification_model.dart';

class LocalAuthAccountModel {
  const LocalAuthAccountModel({
    required this.username,
    required this.email,
    required this.salt,
    required this.passwordHash,
    this.notifications = const [],
  });

  final String username;
  final String email;
  final String salt;
  final String passwordHash;
  final List<AppNotificationModel> notifications;

  String get emailOrUsername => email;

  Map<String, dynamic> toJson() => {
    'username': username,
    'email': email,
    'emailOrUsername': email,
    'salt': salt,
    'passwordHash': passwordHash,
    'notifications': notifications
        .map((notification) => notification.toJson())
        .toList(),
  };

  factory LocalAuthAccountModel.fromJson(Map<String, dynamic> json) {
    final legacyEmail = json['emailOrUsername'] as String?;
    final email = json['email'] as String? ?? legacyEmail;
    if (email == null) {
      throw const FormatException('Local account email is missing.');
    }

    final notificationsJson = json['notifications'] as List<dynamic>? ?? [];
    return LocalAuthAccountModel(
      username: json['username'] as String? ?? email,
      email: email,
      salt: json['salt'] as String,
      passwordHash: json['passwordHash'] as String,
      notifications: notificationsJson
          .map(
            (notification) => AppNotificationModel.fromJson(
              notification as Map<String, dynamic>,
            ),
          )
          .toList(),
    );
  }
}
