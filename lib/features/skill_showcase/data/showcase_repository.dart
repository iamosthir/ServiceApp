import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/errors/error_handler.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/paginated_response.dart';
import 'models/skill_showcase_model.dart';

class SkillShowcaseRepository extends BaseRepository {
  SkillShowcaseRepository(super.dio);

  // ─── List ─────────────────────────────────────────────────────────

  /// `GET /skill-showcases` — paginated list.
  /// Query params: `category_id`, `search`, `per_page`, `page`.
  Future<Result<PaginatedResponse<SkillShowcaseModel>>> listShowcases({
    int? categoryId,
    String? search,
    int perPage = 15,
    int page = 1,
  }) {
    return get<PaginatedResponse<SkillShowcaseModel>>(
      ApiEndpoints.skillShowcases.list,
      queryParameters: {
        'category_id': ?categoryId,
        if (search != null && search.isNotEmpty) 'search': search,
        'per_page': perPage,
        'page': page,
      },
      mapper: _showcasePaginatorMapper,
    );
  }

  // ─── Detail ───────────────────────────────────────────────────────

  /// `GET /skill-showcases/{id}` — full detail with images.
  Future<Result<SkillShowcaseModel>> showShowcase(String id) {
    return get<SkillShowcaseModel>(
      ApiEndpoints.skillShowcases.detail(id),
      mapper: (json) =>
          SkillShowcaseModel.fromJson(json as Map<String, dynamic>),
    );
  }

  // ─── Create ───────────────────────────────────────────────────────

  /// `POST /skill-showcases` — multipart create. `images` is a list of
  /// file paths sent as `images[]`.
  Future<Result<SkillShowcaseModel>> createShowcase({
    required String titleAr,
    String? titleEn,
    required String descriptionAr,
    String? descriptionEn,
    String? technicalDetails,
    int? categoryId,
    List<String> imagePaths = const [],
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry('title_ar', titleAr));
    if (titleEn != null && titleEn.isNotEmpty) {
      formData.fields.add(MapEntry('title_en', titleEn));
    }
    formData.fields.add(MapEntry('description_ar', descriptionAr));
    if (descriptionEn != null && descriptionEn.isNotEmpty) {
      formData.fields.add(MapEntry('description_en', descriptionEn));
    }
    if (technicalDetails != null && technicalDetails.isNotEmpty) {
      formData.fields.add(MapEntry('technical_details', technicalDetails));
    }
    if (categoryId != null) {
      formData.fields.add(MapEntry('category_id', categoryId.toString()));
    }

    for (final path in imagePaths) {
      if (path.isEmpty) continue;
      formData.files.add(
        MapEntry('images[]', await MultipartFile.fromFile(path)),
      );
    }

    return _safeMultipart(
      () => dio.post<dynamic>(
        ApiEndpoints.skillShowcases.create,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      ),
      (json) => SkillShowcaseModel.fromJson(json as Map<String, dynamic>),
    );
  }

  // ─── Update ───────────────────────────────────────────────────────

  /// `PUT /skill-showcases/{id}` — JSON update for text fields only.
  /// The Postman spec doesn't include image edits on update — the API
  /// accepts text fields only; images remain whatever was uploaded at
  /// create time.
  Future<Result<SkillShowcaseModel>> updateShowcase({
    required int id,
    String? titleAr,
    String? titleEn,
    String? descriptionAr,
    String? descriptionEn,
    String? technicalDetails,
    int? categoryId,
  }) {
    final body = <String, dynamic>{
      'title_ar': ?titleAr,
      'title_en': ?titleEn,
      'description_ar': ?descriptionAr,
      'description_en': ?descriptionEn,
      'technical_details': ?technicalDetails,
      'category_id': ?categoryId,
    };
    return put<SkillShowcaseModel>(
      ApiEndpoints.skillShowcases.update(id.toString()),
      data: body,
      mapper: (json) =>
          SkillShowcaseModel.fromJson(json as Map<String, dynamic>),
    );
  }

  // ─── Delete ───────────────────────────────────────────────────────

  /// `DELETE /skill-showcases/{id}` — remove the current user's showcase.
  Future<Result<void>> deleteShowcase(int id) {
    return delete<void>(
      ApiEndpoints.skillShowcases.delete(id.toString()),
      mapper: (_) {},
    );
  }

  // ─── Internal helpers ─────────────────────────────────────────────

  Future<Result<T>> _safeMultipart<T>(
    Future<Response<dynamic>> Function() request,
    T Function(dynamic json) mapper,
  ) async {
    try {
      final response = await request();
      final body = response.data;
      final data = (body is Map<String, dynamic> && body.containsKey('data'))
          ? body['data']
          : body;
      return Success<T>(mapper(data));
    } on DioException catch (e, st) {
      final appException = e.error is AppException
          ? e.error as AppException
          : ErrorHandler.handle(e, st);
      return Failure<T>(appException);
    } catch (e, st) {
      return Failure<T>(ErrorHandler.handle(e, st));
    }
  }
}

/// The list endpoint returns `{ skill_showcases: [...], meta: {...} }`
/// after BaseRepository._unwrap strips the outer `data` envelope. This
/// differs from the standard `{ data: [...], meta: {...} }` shape, so we
/// remap the key before handing off to [PaginatedResponse.fromJson].
PaginatedResponse<SkillShowcaseModel> _showcasePaginatorMapper(dynamic json) {
  if (json is List) {
    return PaginatedResponse<SkillShowcaseModel>.fromJson(
      {'data': json, 'meta': const <String, dynamic>{}},
      SkillShowcaseModel.fromJson,
    );
  }
  if (json is Map<String, dynamic>) {
    // Remap `skill_showcases` → `data` so PaginatedResponse can parse it.
    final remapped = <String, dynamic>{
      'data': json['skill_showcases'] ?? json['data'] ?? [],
      'meta': json['meta'] ?? json,
    };
    return PaginatedResponse<SkillShowcaseModel>.fromJson(
      remapped,
      SkillShowcaseModel.fromJson,
    );
  }
  return const PaginatedResponse<SkillShowcaseModel>(
    data: <SkillShowcaseModel>[],
    meta: PaginationMeta(
      currentPage: 1,
      lastPage: 1,
      perPage: 0,
      total: 0,
      from: 0,
      to: 0,
    ),
  );
}

final showcaseRepositoryProvider = Provider<SkillShowcaseRepository>((ref) {
  return SkillShowcaseRepository(ref.watch(dioProvider));
});
