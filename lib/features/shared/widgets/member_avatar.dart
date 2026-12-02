import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// A circular avatar showing the member's initials on a teal background.
class MemberAvatar extends StatelessWidget {
  final String name;
  final double radius;

  const MemberAvatar({super.key, required this.name, this.radius = 20});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF0E9488)],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials(name),
        style: TextStyle(
          color: Colors.white,
          fontSize: radius * 0.78,
          fontWeight: FontWeight.w700,
          height: 1,
        ),
      ),
    );
  }

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '؟';
    if (parts.length == 1) {
      return parts.first.characters.first;
    }
    return parts.first.characters.first + (parts[1].characters.first);
  }
}
