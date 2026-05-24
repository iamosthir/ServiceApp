/// Mixin for models that carry `nameAr` / `nameEn` pairs.
///
/// Provides a single [localizedName] getter and a static helper
/// [pickByLocale] for one-off use without the mixin.
///
/// Usage:
/// ```dart
/// class CategoryModel with LocalizedName {
///   @override final String nameAr;
///   @override final String nameEn;
///   // ...
/// }
///
/// // Then in widget code:
/// Text(category.localizedName(locale.languageCode))
/// ```
mixin LocalizedName {
  String get nameAr;
  String get nameEn;

  /// Returns the name matching [languageCode], falling back to English.
  String localizedName(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  /// Returns the description matching [languageCode], if the model has
  /// description fields. Override in subclasses that carry descriptions.
  String? localizedDescription(String languageCode) => null;
}

/// Standalone helper for models that can't use the mixin (e.g. because
/// the fields have different names or come from a raw JSON map).
String pickByLocale({
  required String ar,
  required String en,
  required String languageCode,
}) =>
    languageCode == 'ar' ? ar : en;
