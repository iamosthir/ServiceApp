import '../../../../core/config/api_config.dart';
import '../../../chat/data/models/conversation_model.dart';
import '../../../home/data/models/category_model.dart';
import '../../../reviews/data/models/review_model.dart';
import 'order_status.dart';

/// Mirrors a single entry in `data.service_requests[]` from
/// `GET /service-requests` and the full payload from
/// `GET/PUT /service-requests/{uuid}` (and its accept/reject/status/cancel
/// siblings). All sub-objects are nullable because the API trims unrelated
/// fields on some mutation responses (e.g. reject returns a thinner shape).
class ServiceRequestModel {
  final int id;
  final String uuid;
  final String title;
  final String description;
  final OrderStatus status;
  final OrderUserSummary? customer;
  final OrderUserSummary? professional;
  final CategoryModel? category;
  final CategoryModel? subcategory;
  final OrderLocation? customerLocation;
  final double? estimatedPrice;
  final double? finalPrice;
  final String? rejectionReason;
  final String? cancellationReason;
  final String? cancelledBy;
  final String? notes;
  final List<String> images;
  final OrderTimestamps timestamps;

  /// The customer's review of this completed order, if one has been
  /// submitted. `null` while the order is still in flight or after
  /// completion if no review has been left yet — the UI uses this to
  /// decide whether to show a "Rate service" CTA.
  final ReviewModel? review;

  /// Only populated by the `PUT /service-requests/{uuid}/accept` endpoint,
  /// which embeds the (newly created or existing) chat conversation in the
  /// same response so the UI can jump straight into it without a second
  /// round trip. Null on every other service-request response.
  final ConversationModel? conversation;

  const ServiceRequestModel({
    required this.id,
    required this.uuid,
    required this.title,
    required this.description,
    required this.status,
    this.customer,
    this.professional,
    this.category,
    this.subcategory,
    this.customerLocation,
    this.estimatedPrice,
    this.finalPrice,
    this.rejectionReason,
    this.cancellationReason,
    this.cancelledBy,
    this.notes,
    this.images = const [],
    this.timestamps = const OrderTimestamps(),
    this.review,
    this.conversation,
  });

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    return ServiceRequestModel(
      id: _asInt(json['id']) ?? 0,
      uuid: json['uuid'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: OrderStatus.tryParse(json['status'] as String?) ??
          OrderStatus.pending,
      customer: json['customer'] is Map<String, dynamic>
          ? OrderUserSummary.fromJson(json['customer'] as Map<String, dynamic>)
          : null,
      professional: json['professional'] is Map<String, dynamic>
          ? OrderUserSummary.fromJson(
              json['professional'] as Map<String, dynamic>,
            )
          : null,
      category: json['category'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      subcategory: json['subcategory'] is Map<String, dynamic>
          ? CategoryModel.fromJson(json['subcategory'] as Map<String, dynamic>)
          : null,
      customerLocation: json['customer_location'] is Map<String, dynamic>
          ? OrderLocation.fromJson(
              json['customer_location'] as Map<String, dynamic>,
            )
          : null,
      estimatedPrice: _asDouble(json['estimated_price']),
      finalPrice: _asDouble(json['final_price']),
      rejectionReason: json['rejection_reason'] as String?,
      cancellationReason: json['cancellation_reason'] as String?,
      cancelledBy: json['cancelled_by'] as String?,
      notes: json['notes'] as String?,
      images: (json['images'] as List?)
              ?.whereType<String>()
              .map(ApiConfig.imageUrl)
              .toList() ??
          const [],
      timestamps: json['timestamps'] is Map<String, dynamic>
          ? OrderTimestamps.fromJson(
              json['timestamps'] as Map<String, dynamic>,
            )
          : const OrderTimestamps(),
      review: json['review'] is Map<String, dynamic>
          ? ReviewModel.fromJson(json['review'] as Map<String, dynamic>)
          : null,
      conversation: json['conversation'] is Map<String, dynamic>
          ? ConversationModel.fromJson(
              json['conversation'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  /// Effective price to display: the final price once set, otherwise
  /// the estimate captured at creation time.
  double? get effectivePrice => finalPrice ?? estimatedPrice;
}

/// Customer / professional summary embedded in service request payloads.
/// The full user profile lives behind `GET /professionals/{id}` etc.
class OrderUserSummary {
  final int id;
  final String uuid;
  final String fullName;
  final String? avatarUrl;
  final String? phone;

  const OrderUserSummary({
    required this.id,
    required this.uuid,
    required this.fullName,
    this.avatarUrl,
    this.phone,
  });

  factory OrderUserSummary.fromJson(Map<String, dynamic> json) {
    return OrderUserSummary(
      id: _asInt(json['id']) ?? 0,
      uuid: json['uuid'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      avatarUrl: json['avatar_url'] as String?,
      phone: json['phone'] as String?,
    );
  }

  String get avatarFullUrl => ApiConfig.imageUrl(avatarUrl);

  /// First letter of the full name, used as an avatar fallback in the
  /// professional dashboard incoming-request cards.
  String get initial =>
      fullName.isNotEmpty ? fullName[0].toUpperCase() : '?';
}

class OrderLocation {
  final double? latitude;
  final double? longitude;
  final String? address;

  const OrderLocation({this.latitude, this.longitude, this.address});

  factory OrderLocation.fromJson(Map<String, dynamic> json) {
    return OrderLocation(
      latitude: _asDouble(json['latitude']),
      longitude: _asDouble(json['longitude']),
      address: json['address'] as String?,
    );
  }
}

class OrderTimestamps {
  final DateTime? createdAt;
  final DateTime? acceptedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? updatedAt;

  const OrderTimestamps({
    this.createdAt,
    this.acceptedAt,
    this.startedAt,
    this.completedAt,
    this.updatedAt,
  });

  factory OrderTimestamps.fromJson(Map<String, dynamic> json) {
    return OrderTimestamps(
      createdAt: _asDate(json['created_at']),
      acceptedAt: _asDate(json['accepted_at']),
      startedAt: _asDate(json['started_at']),
      completedAt: _asDate(json['completed_at']),
      updatedAt: _asDate(json['updated_at']),
    );
  }
}

/// One page of `GET /service-requests`. The API wraps the array with
/// pagination metadata under `data: { service_requests, meta }`, so the
/// repository's mapper receives that whole inner object after envelope
/// stripping in `BaseRepository._unwrap`.
class ServiceRequestsPage {
  final List<ServiceRequestModel> items;
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;

  const ServiceRequestsPage({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
  });

  bool get hasNextPage => currentPage < lastPage;

  factory ServiceRequestsPage.fromJson(Map<String, dynamic> json) {
    final rawList = json['service_requests'];
    final items = rawList is List
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map(ServiceRequestModel.fromJson)
            .toList()
        : <ServiceRequestModel>[];
    final meta = json['meta'] is Map<String, dynamic>
        ? json['meta'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return ServiceRequestsPage(
      items: items,
      currentPage: _asInt(meta['current_page']) ?? 1,
      lastPage: _asInt(meta['last_page']) ?? 1,
      perPage: _asInt(meta['per_page']) ?? items.length,
      total: _asInt(meta['total']) ?? items.length,
    );
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double? _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

DateTime? _asDate(dynamic value) {
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  if (value is DateTime) return value;
  return null;
}
