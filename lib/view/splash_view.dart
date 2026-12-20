import 'dart:async';

import 'package:flutter/material.dart';

import '../controller/splash_controller.dart';
import '../model/app_info.dart';
import '../const/app_colors.dart';
import 'login_view.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  final SplashController _controller = SplashController();

  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    final curved = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(curved);

    _animationController.forward();
    unawaited(_navigateToLogin());
  }

  Future<void> _navigateToLogin() async {
    await _controller.waitForSplash();
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => const LoginView()));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Center(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Image.asset(
                  AppInfo.logoPath,
                  width: 220,
                  height: 220,
                  semanticLabel: '${AppInfo.name} logo',
                ),
              ),
            ),
          ),

          const Positioned(
            left: 0,
            right: 0,
            bottom: 60,
            child: Center(
              child: CircularProgressIndicator(
                color: AppColors.headerOrange,
                strokeWidth: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
