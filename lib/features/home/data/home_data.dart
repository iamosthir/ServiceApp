import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';

/// Featured-skills mock. The `skill_showcases` endpoint is not yet
/// wired into the home screen — this block keeps the section populated
/// with static data so the UI layout stays identical until the real
/// endpoint lands.
class FeaturedSkill {
  final String id;
  final String title;
  final String authorName;
  final Color accent;
  final Color background;
  final IconData illustration;
  final double rating;
  final int orders;
  final bool verified;

  const FeaturedSkill({
    required this.id,
    required this.title,
    required this.authorName,
    required this.accent,
    required this.background,
    required this.illustration,
    required this.rating,
    required this.orders,
    this.verified = true,
  });
}

const List<FeaturedSkill> kMockSkills = [
  FeaturedSkill(
    id: 's1',
    title: 'Engine diagnostics',
    authorName: 'Hassan M.',
    accent: AppColors.primary,
    background: Color(0xFFE8F8F0),
    illustration: LucideIcons.wrench,
    rating: 4.7,
    orders: 56,
  ),
  FeaturedSkill(
    id: 's2',
    title: 'Interior design',
    authorName: 'Fatima A.',
    accent: AppColors.accent,
    background: Color(0xFFFFF3E8),
    illustration: LucideIcons.home,
    rating: 4.9,
    orders: 83,
  ),
  FeaturedSkill(
    id: 's3',
    title: 'Network setup',
    authorName: 'Omar J.',
    accent: Color(0xFF3B82F6),
    background: Color(0xFFE6F1FB),
    illustration: LucideIcons.wifi,
    rating: 4.5,
    orders: 41,
  ),
];
