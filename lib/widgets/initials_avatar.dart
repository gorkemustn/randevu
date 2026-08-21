import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Müşteri fotoğrafı olmadığından, adının baş harfini gösteren amber-tonlu
/// yuvarlak rozet.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({super.key, required this.label, this.size = 48});

  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final trimmed = label.trim();
    final initial = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Color(0xFF3A2C1C),
        shape: BoxShape.circle,
      ),
      child: Text(
        initial,
        style: TextStyle(
          color: AppTheme.amberSolid,
          fontSize: size * 0.4,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
