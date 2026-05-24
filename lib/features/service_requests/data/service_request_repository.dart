import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import '../../chat/data/models/conversation_model.dart';
import 'models/order_status.dart';
import 'models/service_request_model.dart';

/// Whose perspective we're listing orders from. The Hirfli backend uses
/// these literal strings for the `role` query param on
/// `GET /service-requests`.
enum OrderRole {
  customer,
  professional;

  String get apiValue => switch (this) {
        OrderRole.customer => 'customer',
        OrderRole.professional => 'professional',
      };
}

/// Repository for the `Service Requests` folder of the "Hirfli API v1"
/// Postman collection. Every method returns a [Result] — repositories
/// never throw to the controller layer.
class ServiceRequestRepository extends BaseRepository {
  ServiceRequestRepository(super.dio);

  /// `POST /service-requests`
  ///
  /// Creates a new service request. The backend expects multipart
  /// form-data because the endpoint also accepts optional images.
  Future<Result<ServiceRequestModel>> createServiceRequest({
    required String professionalId,
    required String title,
    required String description,
    int? categoryId,
    int? subcategoryId,
    double? customerLatitude,
    double? customerLongitude,
    String? customerAddress,
    double? estimatedPrice,
    String? notes,
    List<String> imagePaths = const [],
  }) async {
    final formData = FormData.fromMap({
      'professional_id': professionalId,
      'title': title,
      'description': description,
      'category_id': ?categoryId,
      'subcategory_id': ?subcategoryId,
      'customer_latitude': ?customerLatitude,
      'customer_longitude': ?customerLongitude,
      'customer_address': ?customerAddress,
      'estimated_price': ?estimatedPrice,
      'notes': ?notes,
    });

    for (final path in imagePaths) {
      formData.files.add(MapEntry(
        'images[]',
        await MultipartFile.fromFile(path),
      ));
    }

    return post<ServiceRequestModel>(
      ApiEndpoints.serviceRequests.create,
      data: formData,
      mapper: (json) =>
          ServiceRequestModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /service-requests`
  ///
  /// The backend accepts a single optional `status` filter and a `role`
  /// that scopes the result to either the orders this user placed
  /// (`customer`) or the ones they've been assigned (`professional`).
  /// Passing [status] = null returns every status — callers that need
  /// "active only" or "all" do client-side filtering on the result.
  Future<Result<ServiceRequestsPage>> listOrders({
    required OrderRole role,
    OrderStatus? status,
    int page = 1,
    int perPage = 15,
  }) {
    return get<ServiceRequestsPage>(
      ApiEndpoints.serviceRequests.list,
      queryParameters: {
        'role': role.apiValue,
        'status': ?status?.apiValue,
        'page': page,
        'per_page': perPage,
      },
      mapper: (json) =>
          ServiceRequestsPage.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /service-requests/{uuid}` — full detail with nested customer,
  /// professional, category, location, and timestamps.
  Future<Result<ServiceRequestModel>> showOrder(String uuid) {
    return get<ServiceRequestModel>(
      ApiEndpoints.serviceRequests.detail(uuid),
      mapper: (json) =>
          ServiceRequestModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /service-requests/{uuid}/accept` — professional-only. Moves
  /// the request from `pending` → `accepted` and sets `accepted_at`.
  Future<Result<ServiceRequestModel>> acceptOrder(String uuid) {
    return put<ServiceRequestModel>(
      ApiEndpoints.serviceRequests.accept(uuid),
      mapper: (json) =>
          ServiceRequestModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /service-requests/{uuid}/reject` — professional-only.
  /// Backend returns 422 with `service_request.not_pending` if the
  /// request has already moved past `pending`; the caller should surface
  /// that as a friendly "this job has already been claimed" message.
  Future<Result<ServiceRequestModel>> rejectOrder({
    required String uuid,
    required String reason,
  }) {
    return put<ServiceRequestModel>(
      ApiEndpoints.serviceRequests.reject(uuid),
      data: {'reason': reason},
      mapper: (json) =>
          ServiceRequestModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /service-requests/{uuid}/status` — professional-only.
  /// Valid forward transitions: on_the_way → arrived → in_progress → completed.
  /// [finalPrice] is required by the backend when [status] is
  /// `OrderStatus.completed` (the value the customer is actually billed).
  Future<Result<ServiceRequestModel>> updateStatus({
    required String uuid,
    required OrderStatus status,
    double? finalPrice,
  }) {
    return put<ServiceRequestModel>(
      ApiEndpoints.serviceRequests.updateStatus(uuid),
      data: {
        'status': status.apiValue,
        'final_price': ?finalPrice,
      },
      mapper: (json) =>
          ServiceRequestModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `PUT /service-requests/{uuid}/cancel` — either party. The backend
  /// auto-stamps `cancelled_by` based on the authenticated user's role,
  /// so callers don't pass it explicitly.
  Future<Result<ServiceRequestModel>> cancelOrder({
    required String uuid,
    required String reason,
  }) {
    return put<ServiceRequestModel>(
      ApiEndpoints.serviceRequests.cancel(uuid),
      data: {'reason': reason},
      mapper: (json) =>
          ServiceRequestModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `POST /service-requests/{uuid}/initiate-chat` — professional-only.
  /// Creates (or returns the existing) conversation tied to the service
  /// request so the professional can message the customer before
  /// accepting or rejecting. Returns the full conversation payload so
  /// the caller can navigate straight into the chat room.
  Future<Result<ConversationModel>> initiateChat(String uuid) {
    return post<ConversationModel>(
      ApiEndpoints.serviceRequests.initiateChat(uuid),
      mapper: (json) =>
          ConversationModel.fromJson(json as Map<String, dynamic>),
    );
  }
}

final serviceRequestRepositoryProvider =
    Provider<ServiceRequestRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return ServiceRequestRepository(dio);
});
