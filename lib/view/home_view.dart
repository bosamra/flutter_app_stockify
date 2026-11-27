import 'package:flutter/material.dart';

import '../model/app_info.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppInfo.name)),
      body: const Center(child: Text('Welcome to Stockify')),
    );
  }
}
