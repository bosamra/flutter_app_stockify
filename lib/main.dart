import 'package:flutter/material.dart';

import 'model/app_info.dart';
import 'view/splash_view.dart';
import '../const/app_colors.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: AppColors.navyBlue),
      home: const SplashView(),
    );
  }
}
