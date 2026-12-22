import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/local_auth_model.dart';
import '../model/notification_model.dart';

class LocalAuthController {
  static const _accountKey = 'stockify.local_auth.account.v1';
  static const _activeAccountKey = 'stockify.local_auth.active_account.v1';
  static const _passwordIterations = 120000;

  Future<String?> register({
    String? username,
    String? email,
    String? emailOrUsername,
    required String password,
  }) async {
    final accountUsername = (username ?? emailOrUsername ?? '').trim();
    final accountEmail = (email ?? emailOrUsername ?? '').trim().toLowerCase();
    if (accountUsername.isEmpty || accountEmail.isEmpty) {
      return 'Please enter a username and email.';
    }

    final preferences = await SharedPreferences.getInstance();
    final accounts = await _readAccounts(preferences);
    final usernameIdentifier = accountUsername.toLowerCase();
    final emailIdentifier = accountEmail.toLowerCase();
    final identifierExists = accounts.any((account) {
      final identifiers = {
        account.username.trim().toLowerCase(),
        account.email.trim().toLowerCase(),
      };
      return identifiers.contains(usernameIdentifier) ||
          identifiers.contains(emailIdentifier);
    });
    if (identifierExists) {
      return 'An account with this email or username already exists.';
    }

    final salt = _createSalt();
    final account = LocalAuthAccountModel(
      username: accountUsername,
      email: accountEmail,
      salt: salt,
      passwordHash: _derivePasswordHash(salt, password),
      notifications: [
        AppNotificationModel(
          id: 'welcome',
          title: 'Welcome to Stockify!',
          message: 'Your account is ready. Start managing your products, sales, and inventory.',
          createdAt: DateTime.now(),
        ),
      ],
    );
    await _saveAccounts(preferences, [...accounts, account]);
    return null;
  }

  Future<String?> login({
    required String emailOrUsername,
    required String password,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final accounts = await _readAccounts(preferences);
    if (accounts.isEmpty) {
      return 'No local account found. Please sign up first.';
    }
    final suppliedUsername = emailOrUsername.trim().toLowerCase();
    for (final account in accounts) {
      if (suppliedUsername != account.username.trim().toLowerCase() &&
          suppliedUsername != account.email.trim().toLowerCase()) {
        continue;
      }

      final suppliedHash = _derivePasswordHash(account.salt, password);
      if (!_constantTimeEquals(suppliedHash, account.passwordHash)) {
        continue;
      }
      final saved = await preferences.setString(
        _activeAccountKey,
        account.email,
      );
      if (!saved) throw StateError('Could not save the active account.');
      return null;
    }
    return 'The username or password is incorrect.';
  }

  Future<LocalAuthAccountModel?> getAccount() async {
    final preferences = await SharedPreferences.getInstance();
    final accounts = await _readAccounts(preferences);
    if (accounts.isEmpty) return null;

    final activeEmail = preferences.getString(_activeAccountKey)?.toLowerCase();
    for (final account in accounts) {
      if (account.email.toLowerCase() == activeEmail) return account;
    }
    return accounts.first;
  }

  Future<List<AppNotificationModel>> getNotifications() async {
    final account = await getAccount();
    return account?.notifications ?? const [];
  }

  Future<String?> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) return 'Please enter your email.';
    if (newPassword.length < 6) {
      return 'Password must be at least 6 characters.';
    }

    final preferences = await SharedPreferences.getInstance();
    final accounts = await _readAccounts(preferences);
    final accountIndex = accounts.indexWhere(
      (account) => normalizedEmail == account.email.toLowerCase(),
    );
    if (accountIndex < 0) {
      return 'No local account found for this email.';
    }

    final account = accounts[accountIndex];
    final salt = _createSalt();
    final updatedAccount = LocalAuthAccountModel(
      username: account.username,
      email: account.email,
      salt: salt,
      passwordHash: _derivePasswordHash(salt, newPassword),
      notifications: account.notifications,
    );
    accounts[accountIndex] = updatedAccount;
    await _saveAccounts(preferences, accounts);
    return null;
  }

  Future<List<LocalAuthAccountModel>> _readAccounts(
    SharedPreferences preferences,
  ) async {
    final encoded = preferences.getString(_accountKey);
    if (encoded == null) return [];

    final decoded = jsonDecode(encoded);
    if (decoded is List<dynamic>) {
      return decoded
          .map(
            (item) =>
                LocalAuthAccountModel.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    }
    if (decoded is Map<String, dynamic>) {
      return [LocalAuthAccountModel.fromJson(decoded)];
    }
    throw const FormatException('Local account data has an invalid format.');
  }

  Future<void> _saveAccounts(
    SharedPreferences preferences,
    List<LocalAuthAccountModel> accounts,
  ) async {
    final saved = await preferences.setString(
      _accountKey,
      jsonEncode(accounts.map((account) => account.toJson()).toList()),
    );
    if (!saved) throw StateError('Could not save local accounts.');
  }

  String _createSalt() {
    final random = Random.secure();
    return List.generate(
      24,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  String _derivePasswordHash(String salt, String password) {
    final saltBytes = utf8.encode(salt);
    final passwordBytes = utf8.encode(password);
    final firstBlock = Hmac(
      sha256,
      passwordBytes,
    ).convert([...saltBytes, 0, 0, 0, 1]).bytes;
    final result = List<int>.of(firstBlock);
    var current = firstBlock;

    for (var iteration = 1; iteration < _passwordIterations; iteration++) {
      current = Hmac(sha256, passwordBytes).convert(current).bytes;
      for (var index = 0; index < result.length; index++) {
        result[index] ^= current[index];
      }
    }

    return result.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  }

  bool _constantTimeEquals(String first, String second) {
    if (first.length != second.length) return false;
    var difference = 0;
    for (var index = 0; index < first.length; index++) {
      difference |= first.codeUnitAt(index) ^ second.codeUnitAt(index);
    }
    return difference == 0;
  }
}
