import 'package:flutter/material.dart';

import '../const/app_colors.dart';
import '../model/account_model.dart';
import 'profile_avatar.dart';

class ProfilePageHeader extends StatelessWidget {
  const ProfilePageHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.profile,
    required this.onNotifications,
    required this.onProfileTap,
  });

  final String eyebrow;
  final String title;
  final AccountProfileModel profile;
  final VoidCallback onNotifications;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 98,
      padding: const EdgeInsets.fromLTRB(18, 14, 12, 10),
      decoration: const BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(18)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  eyebrow,
                  style: const TextStyle(
                    color: Color(0xFFBDB1C9),
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: onNotifications,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.notifications_none_rounded, size: 19),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onProfileTap,
            borderRadius: BorderRadius.circular(11),
            child: ProfileAvatar(
              profile: profile,
              size: 36,
              borderRadius: 11,
              backgroundColor: const Color(0xFF633A87),
              borderColor: const Color(0xFF8F68B2),
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}
