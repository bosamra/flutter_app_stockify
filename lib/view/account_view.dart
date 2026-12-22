import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../const/app_colors.dart';
import '../controller/account_controller.dart';
import '../local_database/local_data_controller.dart';
import '../model/account_model.dart';
import 'notifications_view.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_page_header.dart';

class AccountView extends StatefulWidget {
  const AccountView({
    super.key,
    required this.onNavigateHome,
    required this.onNavigateProducts,
    required this.onNavigateSupply,
    required this.onNavigateSales,
    required this.onNavigateReports,
    this.onSignOut,
  });

  final VoidCallback onNavigateHome;
  final VoidCallback onNavigateProducts;
  final VoidCallback onNavigateSupply;
  final VoidCallback onNavigateSales;
  final VoidCallback onNavigateReports;
  final VoidCallback? onSignOut;

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  final AccountController _controller = AccountController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      await _controller.loadProfile();
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(
          'Could not load account profile: ${error.message ?? error.code}',
        );
      }
    } on FormatException catch (error) {
      if (mounted) {
        _showMessage('Local account data is invalid: ${error.message}');
      }
    } on StateError catch (error) {
      if (mounted) _showMessage(error.message.toString());
    }
  }

  void _openNotifications() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const NotificationsView()));
  }

  Future<void> _setNotificationsEnabled(bool enabled) async {
    try {
      await _controller.setNotificationsEnabled(enabled);
    } on LocalDataException catch (error) {
      _showMessage(error.message);
    } on PlatformException catch (error) {
      _showMessage(
        'Could not save notification setting: ${error.message ?? error.code}',
      );
    }
  }

  Future<void> _showProfileImageOptions() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    try {
      await _controller.changeProfileImage(source);
    } on PlatformException catch (error) {
      _showMessage(
        'Could not change profile photo: ${error.message ?? error.code}',
      );
    } on FileSystemException catch (error) {
      _showMessage('Could not save profile photo: ${error.message}');
    } on StateError catch (error) {
      _showMessage(error.message.toString());
    }
  }

  void _showAccountInfo(AccountSettingModel setting) {
    final details = switch (setting.type) {
      AccountSettingType.business =>
        'Store: ${_controller.profile.storeName}\nProfile: ${_controller.profile.name}\nEmail: ${_controller.profile.email}',
      AccountSettingType.team => 'Alex Morgan · Administrator\nJordan Lee · Manager\nSam Taylor · Sales\nCasey Kim · Inventory',
      AccountSettingType.payments => 'Demo payment methods: Cash and card. No payment is processed or stored by this prototype.',
      AccountSettingType.notifications =>
        'Sales and inventory notifications are stored on this device.',
      AccountSettingType.preferences =>
        'Currency: USD\nLanguage: English\nTheme: System default',
    };
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(setting.title),
        content: Text(details),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: ProfilePageHeader(
              eyebrow: 'BUSINESS SETTINGS',
              title: 'Account',
              profile: _controller.profile,
              onNotifications: _openNotifications,
              onProfileTap: () => _showAccountInfo(
                AccountSettingModel(
                  type: AccountSettingType.business,
                  title: 'Profile',
                  subtitle: _controller.profile.role,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            sliver: SliverToBoxAdapter(child: _buildProfileCard()),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(17),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDark.withValues(alpha: 0.06),
                      blurRadius: 16,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: _controller.settings.take(4).indexed.map((entry) {
                    final setting = entry.$2;
                    return Column(
                      children: [
                        if (entry.$1 > 0) _buildDivider(),
                        _AccountSettingRow(
                          icon: _settingIcon(setting.type),
                          title: setting.title,
                          subtitle: setting.subtitle,
                          onTap: setting.hasToggle
                              ? null
                              : () => _showAccountInfo(setting),
                          trailing: setting.hasToggle
                              ? Switch(
                                  value: _controller.notificationsEnabled,
                                  onChanged: _setNotificationsEnabled,
                                  activeTrackColor: const Color(0xFFFF6B0A),
                                  activeThumbColor: Colors.white,
                                  inactiveThumbColor: Colors.white,
                                  inactiveTrackColor: const Color(0xFFD8D3DD),
                                )
                              : null,
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: SliverToBoxAdapter(
              child: _AccountSettingRow(
                icon: _settingIcon(AccountSettingType.preferences),
                title: _controller.settings.last.title,
                subtitle: _controller.settings.last.subtitle,
                onTap: () => _showAccountInfo(_controller.settings.last),
              ),
            ),
          ),
          if (widget.onSignOut != null)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverToBoxAdapter(
                child: OutlinedButton.icon(
                  onPressed: widget.onSignOut,
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign out'),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 76)),
        ],
      ),
    );
  }

  IconData _settingIcon(AccountSettingType type) {
    return switch (type) {
      AccountSettingType.business => Icons.storefront_outlined,
      AccountSettingType.team => Icons.people_outline_rounded,
      AccountSettingType.payments => Icons.credit_card_outlined,
      AccountSettingType.notifications => Icons.notifications_none_rounded,
      AccountSettingType.preferences => Icons.settings_outlined,
    };
  }

  Widget _buildProfileCard() {
    return Container(
      height: 207,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF28133D), Color(0xFF1F0D32), Color(0xFF1B0C2C)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -32,
            top: -50,
            child: Container(
              width: 190,
              height: 190,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [Color(0x774E2A70), Color(0x001B0C2C)],
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 76,
                  height: 76,
                  child: Stack(
                    children: [
                      ProfileAvatar(
                        profile: _controller.profile,
                        size: 64,
                        borderRadius: 20,
                        backgroundColor: const Color(0xFF43245F),
                        borderColor: const Color(0xFF79559A),
                        borderWidth: 4,
                        fontSize: 13,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 8,
                        child: Material(
                          color: const Color(0xFFFF6B24),
                          shape: const CircleBorder(
                            side: BorderSide(color: Colors.white, width: 2),
                          ),
                          child: Tooltip(
                            message: 'Change profile photo',
                            child: InkWell(
                              onTap: _showProfileImageOptions,
                              customBorder: const CircleBorder(),
                              child: const SizedBox(
                                width: 28,
                                height: 28,
                                child: Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 15,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _controller.profile.name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _controller.profile.role,
                  style: TextStyle(color: Color(0xFFC9BED1), fontSize: 10),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.storefront_outlined,
                        color: Colors.white,
                        size: 12,
                      ),
                      SizedBox(width: 5),
                      Text(
                        _controller.profile.storeName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return const Padding(
      padding: EdgeInsets.only(left: 58),
      child: Divider(height: 1, color: Color(0xFFF0EDF2)),
    );
  }
}

class _AccountSettingRow extends StatelessWidget {
  const _AccountSettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: 58,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1EAF8),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: const Color(0xFF7442A6), size: 17),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Color(0xFF292130),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: Color(0xFF8A8291),
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
                trailing ??
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF9B93A1),
                      size: 18,
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
