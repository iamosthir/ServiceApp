import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_network_image.dart';

enum AppAvatarSize { small, medium, large, xlarge }

class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final AppAvatarSize size;
  final bool showBorder;
  final VoidCallback? onTap;

  const AppAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = AppAvatarSize.medium,
    this.showBorder = false,
    this.onTap,
  });

  double get _diameter {
    switch (size) {
      case AppAvatarSize.small:
        return 40;
      case AppAvatarSize.medium:
        return 56;
      case AppAvatarSize.large:
        return 80;
      case AppAvatarSize.xlarge:
        return 120;
    }
  }

  double get _fontSize {
    switch (size) {
      case AppAvatarSize.small:
        return 14;
      case AppAvatarSize.medium:
        return 20;
      case AppAvatarSize.large:
        return 28;
      case AppAvatarSize.xlarge:
        return 40;
    }
  }

  String _initials() {
    final n = name?.trim();
    if (n == null || n.isEmpty) return '';
    final parts = n.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.characters.first.toUpperCase();
    }
    return (parts.first.characters.first + parts.last.characters.first)
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final diameter = _diameter;
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;

    Widget avatar = Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary,
        border: showBorder
            ? Border.all(color: Colors.white, width: 2)
            : null,
        image: hasImage
            ? DecorationImage(
                image: AppCachedImageProvider(imageUrl!),
                fit: BoxFit.cover,
              )
            : null,
      ),
      alignment: Alignment.center,
      child: hasImage
          ? null
          : Text(
              _initials(),
              style: TextStyle(
                color: Colors.white,
                fontSize: _fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
    );

    if (onTap == null) return avatar;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: avatar,
    );
  }
}
