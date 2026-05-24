import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/store_model.dart';

/// Color palette used to style placeholder banners, logos, and product
/// tiles when the API has not provided an image. The palette is keyed
/// off `store_type` so the look mirrors the original mockups, which
/// used a violet/blue/orange tritone for the three store kinds.
class StorePalette {
  final Color bannerBg;
  final Color bannerFg;
  final Color logoBg;

  const StorePalette({
    required this.bannerBg,
    required this.bannerFg,
    required this.logoBg,
  });

  static const StorePalette _handmade = StorePalette(
    bannerBg: Color(0xFFE8F8F0),
    bannerFg: AppColors.primary,
    logoBg: AppColors.primary,
  );

  static const StorePalette _nonHandmade = StorePalette(
    bannerBg: Color(0xFFFFF3E8),
    bannerFg: Color(0xFFFF8C42),
    logoBg: Color(0xFFFF8C42),
  );

  static const StorePalette _mixed = StorePalette(
    bannerBg: Color(0xFFF3E8FF),
    bannerFg: Color(0xFF8B5CF6),
    logoBg: Color(0xFF8B5CF6),
  );

  static StorePalette forStore(StoreModel store) => forType(store.storeType);

  static StorePalette forType(StoreType type) {
    switch (type) {
      case StoreType.handmade:
        return _handmade;
      case StoreType.nonHandmade:
        return _nonHandmade;
      case StoreType.mixed:
        return _mixed;
    }
  }
}

/// Soft pastel pair used on product placeholder tiles when the product
/// has no image. Picked deterministically per product slug so the same
/// product gets the same color across rebuilds.
class ProductTint {
  final Color bg;
  final Color fg;

  const ProductTint({required this.bg, required this.fg});

  static const List<ProductTint> _palette = <ProductTint>[
    ProductTint(bg: Color(0xFFF3E8FF), fg: Color(0xFF8B5CF6)),
    ProductTint(bg: Color(0xFFE6F1FB), fg: Color(0xFF3B82F6)),
    ProductTint(bg: Color(0xFFFFF3E8), fg: Color(0xFFFF8C42)),
    ProductTint(bg: Color(0xFFE8F8F0), fg: AppColors.primary),
  ];

  static ProductTint forKey(String key) {
    if (key.isEmpty) return _palette.first;
    final hash = key.codeUnits.fold<int>(0, (acc, c) => (acc + c) & 0xFFFF);
    return _palette[hash % _palette.length];
  }
}
