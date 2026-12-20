import '../model/app_info.dart';

class SplashController {
  Future<void> waitForSplash() => Future<void>.delayed(AppInfo.splashDuration);
}
