import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../theme/app_colors.dart';

/// Drop-in replacement for [Image.network] that caches images on disk via
/// [CachedNetworkImage]. Provides shimmer placeholder and an error state
/// with a broken-image icon.
///
/// Usage:
/// ```dart
/// AppNetworkImage(
///   imageUrl: professional.avatarUrl,
///   width: 80,
///   height: 80,
///   borderRadius: BorderRadius.circular(12),
/// )
/// ```
class AppNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  const AppNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return _buildError(context);
    }

    Widget image = CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) =>
          placeholder ?? _buildPlaceholder(context),
      errorWidget: (context, url, error) =>
          errorWidget ?? _buildError(context),
      fadeInDuration: const Duration(milliseconds: 200),
      fadeOutDuration: const Duration(milliseconds: 200),
    );

    if (borderRadius != null) {
      image = ClipRRect(borderRadius: borderRadius!, child: image);
    }

    return image;
  }

  Widget _buildPlaceholder(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? AppColors.dDivider : AppColors.divider,
        borderRadius: borderRadius,
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: isDark ? AppColors.dDivider : AppColors.divider,
        borderRadius: borderRadius,
      ),
      alignment: Alignment.center,
      child: Icon(
        LucideIcons.imageOff,
        size: _errorIconSize,
        color: isDark ? AppColors.dTextTertiary : AppColors.textTertiary,
      ),
    );
  }

  double get _errorIconSize {
    if (width != null && height != null) {
      final smaller = width! < height! ? width! : height!;
      return (smaller * 0.3).clamp(16.0, 32.0);
    }
    return 24;
  }
}

/// [ImageProvider] variant for use in [DecorationImage] and [CircleAvatar].
/// Wraps [CachedNetworkImageProvider] to get the same disk caching.
class AppCachedImageProvider extends CachedNetworkImageProvider {
  const AppCachedImageProvider(super.url);
}
