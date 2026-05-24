import '../../../home/data/models/category_model.dart';

export '../../../home/data/models/category_model.dart' show CategoryModel;

/// `GET /categories/{slug}` returns a category with an embedded `children`
/// array. The base [CategoryModel] does not carry children, so we wrap it
/// here for the subcategory drilldown.
class CategoryDetail {
  final CategoryModel category;
  final List<CategoryModel> children;

  const CategoryDetail({
    required this.category,
    required this.children,
  });

  factory CategoryDetail.fromJson(Map<String, dynamic> json) {
    final children = <CategoryModel>[];
    final raw = json['children'];
    if (raw is List) {
      for (final item in raw) {
        if (item is Map<String, dynamic>) {
          children.add(CategoryModel.fromJson(item));
        }
      }
    }
    return CategoryDetail(
      category: CategoryModel.fromJson(json),
      children: children,
    );
  }
}
