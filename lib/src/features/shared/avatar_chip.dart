import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class AvatarChip extends StatelessWidget {
  const AvatarChip({
    super.key,
    required this.name,
    required this.avatarUrl,
    this.size = 34,
  });

  final String name;
  final String avatarUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: context.appPanel,
        shape: BoxShape.circle,
        border: Border.all(color: context.appLine),
      ),
      clipBehavior: Clip.antiAlias,
      child: avatarUrl.isNotEmpty
          ? Image.network(avatarUrl, fit: BoxFit.cover)
          : Center(
              child: Text(
                initials.isEmpty ? '?' : initials,
                style: TextStyle(
                  color: AppColors.lime,
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.32,
                ),
              ),
            ),
    );
  }
}
