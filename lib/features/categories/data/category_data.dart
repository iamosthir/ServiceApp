import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';

class LocalizedText {
  final String en;
  final String ar;

  const LocalizedText(this.en, this.ar);

  String of(Locale locale) =>
      locale.languageCode == 'ar' ? ar : en;
}

extension LocalizedTextX on BuildContext {
  String tr(LocalizedText text) =>
      text.of(Localizations.localeOf(this));
}

class CategoryPalette {
  final Color background;
  final Color foreground;

  const CategoryPalette(this.background, this.foreground);
}

const List<CategoryPalette> kCategoryPalette = [
  CategoryPalette(Color(0xFFE8F8F0), AppColors.primary),
  CategoryPalette(Color(0xFFFFF3E8), AppColors.accent),
  CategoryPalette(Color(0xFFFEF2F2), Color(0xFFEF4444)),
  CategoryPalette(Color(0xFFE6F1FB), Color(0xFF3B82F6)),
  CategoryPalette(Color(0xFFF3E8FF), Color(0xFF8B5CF6)),
  CategoryPalette(Color(0xFFFFF7ED), Color(0xFFD97706)),
  CategoryPalette(Color(0xFFECFDF5), Color(0xFF059669)),
  CategoryPalette(Color(0xFFFEF2F2), Color(0xFFF43F5E)),
  CategoryPalette(Color(0xFFF0FDF4), Color(0xFF16A34A)),
];

class ServiceSubcategory {
  final String slug;
  final LocalizedText name;
  final IconData icon;
  final int paletteIndex;
  final int professionalCount;
  final double nearestKm;

  const ServiceSubcategory({
    required this.slug,
    required this.name,
    required this.icon,
    required this.paletteIndex,
    required this.professionalCount,
    required this.nearestKm,
  });

  CategoryPalette get palette =>
      kCategoryPalette[paletteIndex % kCategoryPalette.length];
}

class ServiceCategory {
  final String slug;
  final LocalizedText name;
  final IconData icon;
  final int paletteIndex;
  final List<ServiceSubcategory> subcategories;

  const ServiceCategory({
    required this.slug,
    required this.name,
    required this.icon,
    required this.paletteIndex,
    required this.subcategories,
  });

  int get subcategoryCount => subcategories.length;

  CategoryPalette get palette =>
      kCategoryPalette[paletteIndex % kCategoryPalette.length];
}

enum ProTagKind { available, busy, mobile, exp3, exp5, exp8, exp10 }

class ProTag {
  final ProTagKind kind;

  const ProTag(this.kind);

  bool get isAvailable => kind == ProTagKind.available;
  bool get isBusy => kind == ProTagKind.busy;
  bool get isMobile => kind == ProTagKind.mobile;
  bool get isExperience =>
      kind == ProTagKind.exp3 ||
      kind == ProTagKind.exp5 ||
      kind == ProTagKind.exp8 ||
      kind == ProTagKind.exp10;
}

class ProfessionalSummary {
  final String id;
  final String name;
  final LocalizedText specialty;
  final Color avatarColor;
  final double rating;
  final double distanceKm;
  final int orders;
  final List<ProTag> tags;
  final bool isOnline;
  final bool isFavorite;

  const ProfessionalSummary({
    required this.id,
    required this.name,
    required this.specialty,
    required this.avatarColor,
    required this.rating,
    required this.distanceKm,
    required this.orders,
    required this.tags,
    required this.isOnline,
    this.isFavorite = false,
  });

  ProfessionalSummary copyWith({bool? isFavorite}) => ProfessionalSummary(
        id: id,
        name: name,
        specialty: specialty,
        avatarColor: avatarColor,
        rating: rating,
        distanceKm: distanceKm,
        orders: orders,
        tags: tags,
        isOnline: isOnline,
        isFavorite: isFavorite ?? this.isFavorite,
      );

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    final first = parts.first.isNotEmpty ? parts.first[0] : '';
    final last = parts.length > 1
        ? parts.last.replaceAll('.', '').characters.first
        : '';
    return (first + last).toUpperCase();
  }
}

class ProfessionalReview {
  final String id;
  final String authorName;
  final Color avatarColor;
  final Color avatarBackground;
  final int stars;
  final LocalizedText relativeDate;
  final LocalizedText text;

  const ProfessionalReview({
    required this.id,
    required this.authorName,
    required this.avatarColor,
    required this.avatarBackground,
    required this.stars,
    required this.relativeDate,
    required this.text,
  });

  String get initials {
    final parts = authorName.trim().split(RegExp(r'\s+'));
    final first = parts.first.isNotEmpty ? parts.first[0] : '';
    final last = parts.length > 1
        ? parts.last.replaceAll('.', '').characters.first
        : '';
    return (first + last).toUpperCase();
  }
}

class ProfessionalDetail {
  final ProfessionalSummary summary;
  final LocalizedText bio;
  final int galleryCount;
  final int memberYears;
  final LocalizedText address;
  final String phone;
  final String whatsapp;
  final int reviewsCount;
  final List<ProfessionalReview> reviews;

  const ProfessionalDetail({
    required this.summary,
    required this.bio,
    required this.galleryCount,
    required this.memberYears,
    required this.address,
    required this.phone,
    required this.whatsapp,
    required this.reviewsCount,
    required this.reviews,
  });
}

// ---------------------------------------------------------------------------
// MOCK DATA
// ---------------------------------------------------------------------------

const List<ServiceSubcategory> _kCarsSubcategories = [
  ServiceSubcategory(
    slug: 'american-car-mechanic',
    name: LocalizedText('American car mechanic', 'ميكانيكي سيارات أمريكية'),
    icon: LucideIcons.wrench,
    paletteIndex: 0,
    professionalCount: 24,
    nearestKm: 0.8,
  ),
  ServiceSubcategory(
    slug: 'korean-car-mechanic',
    name: LocalizedText('Korean car mechanic', 'ميكانيكي سيارات كورية'),
    icon: LucideIcons.wrench,
    paletteIndex: 1,
    professionalCount: 18,
    nearestKm: 1.2,
  ),
  ServiceSubcategory(
    slug: 'japanese-car-mechanic',
    name: LocalizedText('Japanese car mechanic', 'ميكانيكي سيارات يابانية'),
    icon: LucideIcons.wrench,
    paletteIndex: 3,
    professionalCount: 31,
    nearestKm: 0.5,
  ),
  ServiceSubcategory(
    slug: 'body-work',
    name: LocalizedText('Body work / panel beating', 'صيانة هيكل السيارة'),
    icon: LucideIcons.hammer,
    paletteIndex: 2,
    professionalCount: 15,
    nearestKm: 2.1,
  ),
  ServiceSubcategory(
    slug: 'auto-electrical',
    name: LocalizedText('Auto electrical', 'كهرباء السيارات'),
    icon: LucideIcons.zap,
    paletteIndex: 4,
    professionalCount: 9,
    nearestKm: 3.4,
  ),
  ServiceSubcategory(
    slug: 'ac-repair',
    name: LocalizedText('AC repair', 'تصليح المكيفات'),
    icon: LucideIcons.snowflake,
    paletteIndex: 3,
    professionalCount: 12,
    nearestKm: 1.9,
  ),
  ServiceSubcategory(
    slug: 'tires',
    name: LocalizedText('Tires & alignment', 'إطارات وتوازن'),
    icon: LucideIcons.disc,
    paletteIndex: 6,
    professionalCount: 8,
    nearestKm: 1.5,
  ),
  ServiceSubcategory(
    slug: 'oil-change',
    name: LocalizedText('Oil & filter change', 'تغيير زيت وفلتر'),
    icon: LucideIcons.droplet,
    paletteIndex: 5,
    professionalCount: 22,
    nearestKm: 0.9,
  ),
];

const List<ServiceSubcategory> _kHomesSubcategories = [
  ServiceSubcategory(
    slug: 'plumbing',
    name: LocalizedText('Plumbing', 'سباكة'),
    icon: LucideIcons.wrench,
    paletteIndex: 0,
    professionalCount: 19,
    nearestKm: 1.1,
  ),
  ServiceSubcategory(
    slug: 'electrical',
    name: LocalizedText('Electrical wiring', 'تمديدات كهرباء'),
    icon: LucideIcons.zap,
    paletteIndex: 4,
    professionalCount: 14,
    nearestKm: 2.3,
  ),
  ServiceSubcategory(
    slug: 'painting',
    name: LocalizedText('Painting & finishing', 'صباغة وتشطيب'),
    icon: LucideIcons.paintbrush,
    paletteIndex: 1,
    professionalCount: 11,
    nearestKm: 0.7,
  ),
  ServiceSubcategory(
    slug: 'carpentry',
    name: LocalizedText('Carpentry', 'نجارة'),
    icon: LucideIcons.hammer,
    paletteIndex: 5,
    professionalCount: 8,
    nearestKm: 3.0,
  ),
];

const List<ServiceSubcategory> _kHealthSubcategories = [
  ServiceSubcategory(
    slug: 'home-nursing',
    name: LocalizedText('Home nursing', 'تمريض منزلي'),
    icon: LucideIcons.heartPulse,
    paletteIndex: 2,
    professionalCount: 12,
    nearestKm: 1.4,
  ),
  ServiceSubcategory(
    slug: 'physiotherapy',
    name: LocalizedText('Physiotherapy', 'علاج طبيعي'),
    icon: LucideIcons.activity,
    paletteIndex: 3,
    professionalCount: 7,
    nearestKm: 2.0,
  ),
];

const List<ServiceSubcategory> _kTechSubcategories = [
  ServiceSubcategory(
    slug: 'pc-repair',
    name: LocalizedText('PC & laptop repair', 'تصليح حواسيب'),
    icon: LucideIcons.laptop,
    paletteIndex: 3,
    professionalCount: 16,
    nearestKm: 0.6,
  ),
  ServiceSubcategory(
    slug: 'network-setup',
    name: LocalizedText('Network setup', 'تركيب شبكات'),
    icon: LucideIcons.wifi,
    paletteIndex: 0,
    professionalCount: 9,
    nearestKm: 1.8,
  ),
];

const List<ServiceSubcategory> _kBeautySubcategories = [
  ServiceSubcategory(
    slug: 'hair-styling',
    name: LocalizedText('Hair styling', 'تصفيف الشعر'),
    icon: LucideIcons.scissors,
    paletteIndex: 4,
    professionalCount: 14,
    nearestKm: 0.9,
  ),
];

const List<ServiceSubcategory> _kDeliverySubcategories = [
  ServiceSubcategory(
    slug: 'food-delivery',
    name: LocalizedText('Food delivery', 'توصيل طعام'),
    icon: LucideIcons.truck,
    paletteIndex: 5,
    professionalCount: 28,
    nearestKm: 0.4,
  ),
];

const List<ServiceSubcategory> _kEducationSubcategories = [
  ServiceSubcategory(
    slug: 'private-tutor',
    name: LocalizedText('Private tutor', 'مدرس خصوصي'),
    icon: LucideIcons.bookOpen,
    paletteIndex: 6,
    professionalCount: 22,
    nearestKm: 1.3,
  ),
];

const List<ServiceSubcategory> _kLegalSubcategories = [
  ServiceSubcategory(
    slug: 'legal-consultation',
    name: LocalizedText('Legal consultation', 'استشارة قانونية'),
    icon: LucideIcons.fileText,
    paletteIndex: 7,
    professionalCount: 6,
    nearestKm: 2.7,
  ),
];

const List<ServiceSubcategory> _kOtherSubcategories = [
  ServiceSubcategory(
    slug: 'cleaning',
    name: LocalizedText('Cleaning service', 'خدمة تنظيف'),
    icon: LucideIcons.sparkles,
    paletteIndex: 8,
    professionalCount: 33,
    nearestKm: 0.5,
  ),
];

const List<ServiceCategory> kMockServiceCategories = [
  ServiceCategory(
    slug: 'cars',
    name: LocalizedText('Cars', 'سيارات'),
    icon: LucideIcons.car,
    paletteIndex: 0,
    subcategories: _kCarsSubcategories,
  ),
  ServiceCategory(
    slug: 'homes',
    name: LocalizedText('Homes', 'منازل'),
    icon: LucideIcons.home,
    paletteIndex: 1,
    subcategories: _kHomesSubcategories,
  ),
  ServiceCategory(
    slug: 'health',
    name: LocalizedText('Health', 'صحة'),
    icon: LucideIcons.heartPulse,
    paletteIndex: 2,
    subcategories: _kHealthSubcategories,
  ),
  ServiceCategory(
    slug: 'tech',
    name: LocalizedText('Technology', 'تقنية'),
    icon: LucideIcons.laptop,
    paletteIndex: 3,
    subcategories: _kTechSubcategories,
  ),
  ServiceCategory(
    slug: 'beauty',
    name: LocalizedText('Beauty', 'تجميل'),
    icon: LucideIcons.sparkles,
    paletteIndex: 4,
    subcategories: _kBeautySubcategories,
  ),
  ServiceCategory(
    slug: 'delivery',
    name: LocalizedText('Delivery', 'توصيل'),
    icon: LucideIcons.truck,
    paletteIndex: 5,
    subcategories: _kDeliverySubcategories,
  ),
  ServiceCategory(
    slug: 'education',
    name: LocalizedText('Education', 'تعليم'),
    icon: LucideIcons.bookOpen,
    paletteIndex: 6,
    subcategories: _kEducationSubcategories,
  ),
  ServiceCategory(
    slug: 'legal',
    name: LocalizedText('Legal', 'قانوني'),
    icon: LucideIcons.fileText,
    paletteIndex: 7,
    subcategories: _kLegalSubcategories,
  ),
  ServiceCategory(
    slug: 'other',
    name: LocalizedText('Other services', 'خدمات أخرى'),
    icon: LucideIcons.layoutGrid,
    paletteIndex: 8,
    subcategories: _kOtherSubcategories,
  ),
];

const _avA = AppColors.primary;
const _avB = Color(0xFF3B82F6);
const _avC = AppColors.accent;
const _avD = Color(0xFF8B5CF6);

final List<ProfessionalSummary> kMockProfessionalsBySubcategory = [
  ProfessionalSummary(
    id: 'pro-1',
    name: 'Mohammed K.',
    specialty: const LocalizedText(
      'Japanese cars specialist – Toyota, Honda',
      'متخصص بالسيارات اليابانية – تويوتا، هوندا',
    ),
    avatarColor: _avA,
    rating: 4.8,
    distanceKm: 0.8,
    orders: 128,
    tags: const [
      ProTag(ProTagKind.available),
      ProTag(ProTagKind.mobile),
      ProTag(ProTagKind.exp5),
    ],
    isOnline: true,
    isFavorite: true,
  ),
  ProfessionalSummary(
    id: 'pro-2',
    name: 'Tariq H.',
    specialty: const LocalizedText(
      'Honda, Nissan, Mitsubishi engines',
      'محركات هوندا، نيسان، ميتسوبيشي',
    ),
    avatarColor: _avB,
    rating: 4.6,
    distanceKm: 1.5,
    orders: 95,
    tags: const [
      ProTag(ProTagKind.available),
      ProTag(ProTagKind.exp8),
    ],
    isOnline: false,
  ),
  ProfessionalSummary(
    id: 'pro-3',
    name: 'Waseem A.',
    specialty: const LocalizedText(
      'Suzuki, Daihatsu specialist',
      'متخصص سوزوكي ودايهاتسو',
    ),
    avatarColor: _avC,
    rating: 4.3,
    distanceKm: 3.2,
    orders: 42,
    tags: const [
      ProTag(ProTagKind.busy),
      ProTag(ProTagKind.exp3),
    ],
    isOnline: false,
  ),
  ProfessionalSummary(
    id: 'pro-4',
    name: 'Hassan M.',
    specialty: const LocalizedText(
      'Engine diagnostics & tuning',
      'تشخيص المحركات وضبطها',
    ),
    avatarColor: _avD,
    rating: 4.7,
    distanceKm: 2.4,
    orders: 67,
    tags: const [
      ProTag(ProTagKind.available),
      ProTag(ProTagKind.mobile),
      ProTag(ProTagKind.exp10),
    ],
    isOnline: true,
  ),
];

const _reviewMohammed = ProfessionalDetail(
  summary: ProfessionalSummary(
    id: 'pro-1',
    name: 'Mohammed K.',
    specialty: LocalizedText(
      'Japanese car mechanic – Toyota, Honda specialist',
      'ميكانيكي سيارات يابانية – متخصص تويوتا وهوندا',
    ),
    avatarColor: _avA,
    rating: 4.8,
    distanceKm: 0.8,
    orders: 128,
    tags: [
      ProTag(ProTagKind.available),
      ProTag(ProTagKind.mobile),
      ProTag(ProTagKind.exp5),
    ],
    isOnline: true,
    isFavorite: true,
  ),
  bio: LocalizedText(
    'Expert mechanic specializing in Japanese vehicles with over 5 years of experience. Certified Toyota and Honda technician. I offer diagnostics, engine repair, transmission work, and regular maintenance. Available for mobile service — I come to you.',
    'ميكانيكي خبير متخصص في السيارات اليابانية مع أكثر من 5 سنوات من الخبرة. فني معتمد لتويوتا وهوندا. أقدم خدمات التشخيص وإصلاح المحركات وأعمال ناقل الحركة والصيانة الدورية. خدمة متنقلة — أحضر إليك.',
  ),
  galleryCount: 8,
  memberYears: 2,
  address: LocalizedText('Al-Mansour, Baghdad', 'المنصور، بغداد'),
  phone: '+9647701234567',
  whatsapp: '+9647701234567',
  reviewsCount: 47,
  reviews: [
    ProfessionalReview(
      id: 'r1',
      authorName: 'Ahmed H.',
      avatarColor: Color(0xFF3B82F6),
      avatarBackground: Color(0xFFE6F1FB),
      stars: 5,
      relativeDate: LocalizedText('2 days ago', 'قبل يومين'),
      text: LocalizedText(
        'Excellent work on my Toyota Camry engine. Fixed the issue quickly and charged fairly. Highly recommend.',
        'عمل ممتاز على محرك تويوتا كامري. أصلح المشكلة بسرعة وبسعر مناسب. أنصح به بشدة.',
      ),
    ),
    ProfessionalReview(
      id: 'r2',
      authorName: 'Sara K.',
      avatarColor: AppColors.accent,
      avatarBackground: Color(0xFFFFF3E8),
      stars: 4,
      relativeDate: LocalizedText('1 week ago', 'قبل أسبوع'),
      text: LocalizedText(
        'Very professional. Came to my home for the service. A bit slow but quality work.',
        'محترف جداً. أتى إلى منزلي لتقديم الخدمة. بطيء قليلاً لكن العمل عالي الجودة.',
      ),
    ),
    ProfessionalReview(
      id: 'r3',
      authorName: 'Yousef T.',
      avatarColor: AppColors.primary,
      avatarBackground: Color(0xFFE8F8F0),
      stars: 5,
      relativeDate: LocalizedText('3 weeks ago', 'قبل ثلاثة أسابيع'),
      text: LocalizedText(
        'Diagnosed an issue two other shops missed. Honest and skilled.',
        'شخّص مشكلة فاتت ورشتين أخريين. صادق وماهر.',
      ),
    ),
  ],
);

ProfessionalDetail mockProfessionalDetail(String id) {
  // For now every id returns Mohammed K. — replace with API lookup later.
  return _reviewMohammed;
}

ServiceCategory? findCategoryBySlug(String slug) {
  for (final cat in kMockServiceCategories) {
    if (cat.slug == slug) return cat;
  }
  return null;
}

ServiceSubcategory? findSubcategoryBySlug(String categorySlug, String subSlug) {
  final cat = findCategoryBySlug(categorySlug);
  if (cat == null) return null;
  for (final sub in cat.subcategories) {
    if (sub.slug == subSlug) return sub;
  }
  return null;
}
