import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/account_model.dart';
import '../local_database/local_auth_controller.dart';
import '../local_database/local_data_controller.dart';

class AccountController extends ChangeNotifier {
  AccountController({
    LocalDataController? store,
    LocalAuthController? authController,
    ImagePicker? imagePicker,
  }) : _store = store ?? LocalDataController.instance,
       _authController = authController ?? LocalAuthController(),
       _imagePicker = imagePicker ?? ImagePicker() {
    _store.addListener(_onDataChanged);
  }

  static const _profileImageKey = 'stockify.account.profile_image.v1';

  final LocalDataController _store;
  final LocalAuthController _authController;
  final ImagePicker _imagePicker;

  AccountProfileModel _profile = const AccountProfileModel(
    initials: 'AC',
    name: 'Account holder',
    email: '',
    role: 'Store administrator',
    storeName: 'Stockify Central',
  );

  static const List<AccountSettingModel> _settings = [
    AccountSettingModel(
      type: AccountSettingType.business,
      title: 'Business profile',
      subtitle: 'Store details and address',
    ),
    AccountSettingModel(
      type: AccountSettingType.team,
      title: 'Team members',
      subtitle: '4 active members',
    ),
    AccountSettingModel(
      type: AccountSettingType.payments,
      title: 'Payment methods',
      subtitle: 'Cards and POS settings',
    ),
    AccountSettingModel(
      type: AccountSettingType.notifications,
      title: 'Notifications',
      subtitle: 'Sales and stock alerts',
      hasToggle: true,
    ),
    AccountSettingModel(
      type: AccountSettingType.preferences,
      title: 'App preferences',
      subtitle: 'Currency, language and theme',
    ),
  ];

  AccountProfileModel get profile => _profile;
  List<AccountSettingModel> get settings => _settings;
  bool get notificationsEnabled => _store.notificationsEnabled;

  Future<void> loadProfile() async {
    final account = await _authController.getAccount();
    final preferences = await SharedPreferences.getInstance();
    final imagePath = preferences.getString(_profileImageKey);
    final imageExists = imagePath != null && await File(imagePath).exists();

    if (account == null && !imageExists) return;

    _profile = AccountProfileModel(
      initials: account == null
          ? _profile.initials
          : _initialsFor(account.username),
      name: account?.username ?? _profile.name,
      email: account?.email ?? _profile.email,
      role: _profile.role,
      storeName: _profile.storeName,
      imagePath: imageExists ? imagePath : null,
    );
    notifyListeners();
  }

  Future<void> changeProfileImage(ImageSource source) async {
    final pickedImage = await _imagePicker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (pickedImage == null) return;

    final appDirectory = await getApplicationDocumentsDirectory();
    final imageDirectory = Directory(
      '${appDirectory.path}${Platform.pathSeparator}profile_images',
    );
    await imageDirectory.create(recursive: true);

    final extension = _imageExtension(pickedImage.name);
    final imageFile = File(
      '${imageDirectory.path}${Platform.pathSeparator}'
      'profile_${DateTime.now().microsecondsSinceEpoch}.$extension',
    );
    await File(pickedImage.path).copy(imageFile.path);

    final preferences = await SharedPreferences.getInstance();
    final previousImagePath = preferences.getString(_profileImageKey);
    final saved = await preferences.setString(_profileImageKey, imageFile.path);
    if (!saved) {
      await imageFile.delete();
      throw StateError('Could not save the profile photo.');
    }

    _profile = AccountProfileModel(
      initials: _profile.initials,
      name: _profile.name,
      email: _profile.email,
      role: _profile.role,
      storeName: _profile.storeName,
      imagePath: imageFile.path,
    );
    notifyListeners();

    if (previousImagePath != null && previousImagePath != imageFile.path) {
      final previousImage = File(previousImagePath);
      if (await previousImage.exists()) await previousImage.delete();
    }
  }

  String _imageExtension(String name) {
    final separator = name.lastIndexOf('.');
    if (separator < 0 || separator == name.length - 1) return 'jpg';

    final extension = name.substring(separator + 1).toLowerCase();
    return RegExp(r'^[a-z0-9]+$').hasMatch(extension) ? extension : 'jpg';
  }

  Future<void> setNotificationsEnabled(bool enabled) =>
      _store.setNotificationsEnabled(enabled);

  String _initialsFor(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'[\s._-]+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.length > 1) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    if (parts.isEmpty) return 'AC';
    final value = parts.first;
    return value.substring(0, value.length > 1 ? 2 : 1).toUpperCase();
  }

  void _onDataChanged() => notifyListeners();

  @override
  void dispose() {
    _store.removeListener(_onDataChanged);
    super.dispose();
  }
}
