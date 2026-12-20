class AccountProfileModel {
  const AccountProfileModel({
    required this.initials,
    required this.name,
    required this.email,
    required this.role,
    required this.storeName,
    this.imagePath,
  });

  final String initials;
  final String name;
  final String email;
  final String role;
  final String storeName;
  final String? imagePath;
}

class AccountSettingModel {
  const AccountSettingModel({
    required this.type,
    required this.title,
    required this.subtitle,
    this.hasToggle = false,
  });

  final AccountSettingType type;
  final String title;
  final String subtitle;
  final bool hasToggle;
}

enum AccountSettingType { business, team, payments, notifications, preferences }
