import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

/// Circular initials avatar shown in place of a profile photo — the
/// backend has no avatar URL field yet, so this derives initials from
/// the dealer's display name.
class InitialsAvatar extends StatelessWidget {
  final String displayName;
  final double size;

  const InitialsAvatar({super.key, required this.displayName, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final parts =
        displayName
            .trim()
            .split(RegExp(r'\s+'))
            .where((p) => p.isNotEmpty)
            .toList();
    final initials =
        parts.isEmpty
            ? "?"
            : (parts.length == 1
                    ? parts[0][0]
                    : "${parts.first[0]}${parts.last[0]}")
                .toUpperCase();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: AppGradients.goldGradient,
        border: Border.all(color: AppColors.secondary, width: 1.5),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.35,
        ),
      ),
    );
  }
}
