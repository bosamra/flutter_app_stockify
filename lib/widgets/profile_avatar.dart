import 'dart:io';

import 'package:flutter/material.dart';

import '../model/account_model.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.profile,
    required this.size,
    required this.borderRadius,
    required this.backgroundColor,
    required this.borderColor,
    required this.fontSize,
    this.borderWidth = 1,
  });

  final AccountProfileModel profile;
  final double size;
  final double borderRadius;
  final Color backgroundColor;
  final Color borderColor;
  final double fontSize;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    Widget initials() => Center(
      child: Text(
        profile.initials,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    final imagePath = profile.imagePath;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: borderWidth),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          (borderRadius - borderWidth).clamp(0, borderRadius).toDouble(),
        ),
        child: imagePath == null
            ? initials()
            : Image.file(
                File(imagePath),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => initials(),
              ),
      ),
    );
  }
}
