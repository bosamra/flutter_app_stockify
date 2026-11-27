import 'package:flutter/material.dart';

import '../model/app_info.dart';
import '../view/login_view.dart';

class SplashController {
  /// Waits for the splash duration, then replaces the splash with the login screen.
  void startSplash(BuildContext context) {
    Future.delayed(AppInfo.splashDuration, () {
      if (!context.mounted) return;

      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginView()));
    });
  }
}
