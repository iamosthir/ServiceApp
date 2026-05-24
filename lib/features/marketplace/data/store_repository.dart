import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/errors/error_handler.dart';
import '../../../core/models/api_response.dart';
import '../../../core/models/paginated_response.dart';
import 'models/product_model.dart';
import 'models/store_model.dart';

/// Repository for the `Stores` and `Products` folders of the Hirfli API
/// collection. Wraps every endpoint in [Result] so providers stay free
/// of try/catch noise.
class StoreRepository extends BaseRepository {
  StoreRepository(super.dio);

  // ─── Stores ────────────────────────────────────────────────────────

  /// `GET /stores` — paginated list of stores. All filters are optional;
  /// pass only what the UI has set so the backend keeps its defaults.
  ///
  /// [userId] filters to a single owner — used by [myStoreProvider] to
  /// find the signed-in user's own store. The backend may or may not
  /// honor the `user_id` query param; callers should also filter the
  /// returned list client-side as a safety net.
  Future<Result<PaginatedResponse<StoreModel>>> listStores({
    StoreType? storeType,
    int? governorateId,
    int? userId,
    String? q,
    String? sortBy,
    int perPage = 15,
    int page = 1,
  }) {
    return get<PaginatedResponse<StoreModel>>(
      ApiEndpoints.stores.list,
      queryParameters: {
        'store_type': ?storeType?.apiValue,
        'governorate_id': ?governorateId,
        'user_id': ?userId,
        'sort_by': ?sortBy,
        if (q != null && q.isNotEmpty) 'q': q,
        'per_page': perPage,
        'page': page,
      },
      mapper: _storesPaginatorMapper,
    );
  }

  /// `GET /stores/my-stores` — returns all stores owned by the current
  /// user regardless of approval status. The response wraps stores in
  /// `data.stores` with a `meta` block.
  Future<Result<List<StoreModel>>> listMyStores() {
    return get<List<StoreModel>>(
      ApiEndpoints.stores.myStores,
      mapper: (json) {
        if (json is Map<String, dynamic>) {
          final rawList = json['stores'];
          if (rawList is List) {
            return rawList
                .whereType<Map<String, dynamic>>()
                .map(StoreModel.fromJson)
                .toList();
          }
        }
        if (json is List) {
          return json
              .whereType<Map<String, dynamic>>()
              .map(StoreModel.fromJson)
              .toList();
        }
        return <StoreModel>[];
      },
    );
  }

  /// `DELETE /stores/{id}` — soft-delete the store.
  Future<Result<void>> deleteStore(int id) {
    return delete<void>(
      ApiEndpoints.stores.delete(id.toString()),
      mapper: (_) {},
    );
  }

  /// `GET /stores/{slug}` — full store detail. The response embeds an
  /// inline `products` array with the first page of products, but
  /// product pagination uses [listStoreProducts] with the store id.
  Future<Result<StoreModel>> showStore(String slug) {
    return get<StoreModel>(
      ApiEndpoints.stores.detail(slug),
      mapper: (json) => StoreModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /stores` — multipart create. `cover_image` and `logo` are
  /// optional file paths on disk. The store comes back with
  /// `approval_status: pending`.
  Future<Result<StoreModel>> createStore({
    required String nameAr,
    required String nameEn,
    String? descriptionAr,
    String? descriptionEn,
    required StoreType storeType,
    int? governorateId,
    String? phone,
    String? whatsapp,
    String? logoPath,
    String? coverImagePath,
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry('name_ar', nameAr));
    formData.fields.add(MapEntry('name_en', nameEn));
    if (descriptionAr != null) {
      formData.fields.add(MapEntry('description_ar', descriptionAr));
    }
    if (descriptionEn != null) {
      formData.fields.add(MapEntry('description_en', descriptionEn));
    }
    formData.fields.add(MapEntry('store_type', storeType.apiValue));
    if (governorateId != null) {
      formData.fields
          .add(MapEntry('governorate_id', governorateId.toString()));
    }
    if (phone != null && phone.isNotEmpty) {
      formData.fields.add(MapEntry('phone', phone));
    }
    if (whatsapp != null && whatsapp.isNotEmpty) {
      formData.fields.add(MapEntry('whatsapp', whatsapp));
    }

    if (logoPath != null && logoPath.isNotEmpty) {
      formData.files.add(
        MapEntry('logo', await MultipartFile.fromFile(logoPath)),
      );
    }
    if (coverImagePath != null && coverImagePath.isNotEmpty) {
      formData.files.add(
        MapEntry('cover_image', await MultipartFile.fromFile(coverImagePath)),
      );
    }

    return _safeMultipart(
      () => dio.post<dynamic>(
        ApiEndpoints.stores.create,
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      ),
      (json) => StoreModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /stores/{id}` — multipart update with `_method=PUT` override.
  /// Supports logo and cover_image file uploads alongside JSON fields.
  Future<Result<StoreModel>> updateStore({
    required int id,
    String? nameAr,
    String? nameEn,
    String? descriptionAr,
    String? descriptionEn,
    StoreType? storeType,
    int? governorateId,
    String? phone,
    String? whatsapp,
    String? logoPath,
    String? coverImagePath,
  }) async {
    final formData = FormData();
    // Laravel method spoofing for multipart PUT
    formData.fields.add(const MapEntry('_method', 'PUT'));
    if (nameAr != null) formData.fields.add(MapEntry('name_ar', nameAr));
    if (nameEn != null) formData.fields.add(MapEntry('name_en', nameEn));
    if (descriptionAr != null) {
      formData.fields.add(MapEntry('description_ar', descriptionAr));
    }
    if (descriptionEn != null) {
      formData.fields.add(MapEntry('description_en', descriptionEn));
    }
    if (storeType != null) {
      formData.fields.add(MapEntry('store_type', storeType.apiValue));
    }
    if (governorateId != null) {
      formData.fields
          .add(MapEntry('governorate_id', governorateId.toString()));
    }
    if (phone != null) formData.fields.add(MapEntry('phone', phone));
    if (whatsapp != null) {
      formData.fields.add(MapEntry('whatsapp', whatsapp));
    }

    if (logoPath != null && logoPath.isNotEmpty) {
      formData.files.add(
        MapEntry('logo', await MultipartFile.fromFile(logoPath)),
      );
    }
    if (coverImagePath != null && coverImagePath.isNotEmpty) {
      formData.files.add(
        MapEntry(
            'cover_image', await MultipartFile.fromFile(coverImagePath)),
      );
    }

    return _safeMultipart(
      () => dio.post<dynamic>(
        ApiEndpoints.stores.update(id.toString()),
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      ),
      (json) => StoreModel.fromJson(json as Map<String, dynamic>),
    );
  }

  // ─── Products ──────────────────────────────────────────────────────

  /// `GET /stores/{storeId}/products` — paginated product list for one
  /// store, used by the store detail screen's product grid.
  Future<Result<PaginatedResponse<ProductModel>>> listStoreProducts({
    required int storeId,
    String? q,
    int? categoryId,
    int perPage = 12,
    int page = 1,
  }) {
    return get<PaginatedResponse<ProductModel>>(
      ApiEndpoints.stores.products(storeId.toString()),
      queryParameters: {
        if (q != null && q.isNotEmpty) 'q': q,
        'category_id': ?categoryId,
        'per_page': perPage,
        'page': page,
      },
      mapper: _productsPaginatorMapper,
    );
  }

  /// `GET /products/{slug}` — single product with images and the
  /// nested store block.
  Future<Result<ProductModel>> showProduct(String slug) {
    return get<ProductModel>(
      ApiEndpoints.products.detail(slug),
      mapper: (json) => ProductModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /stores/{storeId}/products` — multipart create. `images` is
  /// a list of file paths sent as `images[]`. The first item is treated
  /// as the primary photo by the backend.
  Future<Result<ProductModel>> createProduct({
    required int storeId,
    required String nameAr,
    required String nameEn,
    String? descriptionAr,
    String? descriptionEn,
    double? price,
    int? categoryId,
    bool isActive = true,
    List<String> imagePaths = const [],
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry('name_ar', nameAr));
    formData.fields.add(MapEntry('name_en', nameEn));
    if (descriptionAr != null) {
      formData.fields.add(MapEntry('description_ar', descriptionAr));
    }
    if (descriptionEn != null) {
      formData.fields.add(MapEntry('description_en', descriptionEn));
    }
    if (price != null) {
      formData.fields.add(MapEntry('price', price.toString()));
    }
    if (categoryId != null) {
      formData.fields.add(MapEntry('category_id', categoryId.toString()));
    }
    formData.fields.add(MapEntry('is_active', isActive ? 'true' : 'false'));

    for (final path in imagePaths) {
      if (path.isEmpty) continue;
      formData.files.add(
        MapEntry('images[]', await MultipartFile.fromFile(path)),
      );
    }

    return _safeMultipart(
      () => dio.post<dynamic>(
        ApiEndpoints.stores.products(storeId.toString()),
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      ),
      (json) => ProductModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /products/{id}` — JSON update. Mirror of [createProduct] but
  /// without the multipart shell (image edits are not yet supported by
  /// the backend per the Postman example).
  Future<Result<ProductModel>> updateProduct({
    required int id,
    String? nameAr,
    String? nameEn,
    String? descriptionAr,
    String? descriptionEn,
    double? price,
    int? categoryId,
    bool? isActive,
  }) {
    final body = <String, dynamic>{
      'name_ar': ?nameAr,
      'name_en': ?nameEn,
      'description_ar': ?descriptionAr,
      'description_en': ?descriptionEn,
      'price': ?price,
      'category_id': ?categoryId,
      'is_active': ?isActive,
    };
    return put<ProductModel>(
      ApiEndpoints.products.update(id.toString()),
      data: body,
      mapper: (json) => ProductModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `DELETE /products/{id}` — soft-delete on the backend. Returns
  /// `data: null`, so we map to a unit success.
  Future<Result<void>> deleteProduct(int id) {
    return delete<void>(
      ApiEndpoints.products.delete(id.toString()),
      mapper: (_) {},
    );
  }

  // ─── Internal helpers ──────────────────────────────────────────────

  /// Multipart variant of [BaseRepository._safeCall]. The base class
  /// `upload` helper assumes one file per form field, but we need to
  /// build [FormData] manually for `images[]`, so the safe-call shell
  /// is duplicated here.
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

/// Paginator unwrap for stores. The endpoint examples we have use the
/// standard `{ data, meta }` shape, so [PaginatedResponse.fromJson]
/// works directly. If the backend ever switches to the nested
/// `{ stores: [...] }` shape used by professionals, rewrap here.
PaginatedResponse<StoreModel> _storesPaginatorMapper(dynamic json) {
  if (json is List) {
    // Bare collection — no meta. Synthesize a single-page meta block.
    return PaginatedResponse<StoreModel>.fromJson(
      {'data': json, 'meta': const <String, dynamic>{}},
      StoreModel.fromJson,
    );
  }
  if (json is Map<String, dynamic>) {
    // The API returns `{ stores: [...], meta: {...} }` after envelope
    // unwrap. Remap `stores` → `data` so PaginatedResponse.fromJson
    // can find the item list.
    final normalized = json.containsKey('stores') && !json.containsKey('data')
        ? {'data': json['stores'], 'meta': json['meta']}
        : json;
    return PaginatedResponse<StoreModel>.fromJson(
      normalized,
      StoreModel.fromJson,
    );
  }
  return const PaginatedResponse<StoreModel>(
    data: <StoreModel>[],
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

PaginatedResponse<ProductModel> _productsPaginatorMapper(dynamic json) {
  if (json is List) {
    return PaginatedResponse<ProductModel>.fromJson(
      {'data': json, 'meta': const <String, dynamic>{}},
      ProductModel.fromJson,
    );
  }
  if (json is Map<String, dynamic>) {
    // The API returns `{ products: [...], meta: {...} }` after envelope
    // unwrap. Remap `products` → `data` so PaginatedResponse.fromJson
    // can find the item list.
    final normalized = json.containsKey('products') && !json.containsKey('data')
        ? {'data': json['products'], 'meta': json['meta']}
        : json;
    return PaginatedResponse<ProductModel>.fromJson(
      normalized,
      ProductModel.fromJson,
    );
  }
  return const PaginatedResponse<ProductModel>(
    data: <ProductModel>[],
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

final storeRepositoryProvider = Provider<StoreRepository>((ref) {
  return StoreRepository(ref.watch(dioProvider));
});
