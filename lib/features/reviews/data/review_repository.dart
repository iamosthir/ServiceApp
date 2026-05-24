import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';
import 'models/review_model.dart';

class ReviewRepository extends BaseRepository {
  ReviewRepository(super.dio);

  /// `POST /reviews` — submit a review for a completed service request.
  Future<Result<ReviewModel>> createReview({
    required String serviceRequestUuid,
    required int rating,
    String? comment,
  }) {
    return post<ReviewModel>(
      ApiEndpoints.reviews.create,
      data: {
        'service_request_uuid': serviceRequestUuid,
        'rating': rating,
        if (comment != null && comment.isNotEmpty) 'comment': comment,
      },
      mapper: (json) => ReviewModel.fromJson(json as Map<String, dynamic>),
    );
  }

  /// `GET /reviews/{id}` — fetch a single review.
  Future<Result<ReviewModel>> showReview(String id) {
    return get<ReviewModel>(
      ApiEndpoints.reviews.detail(id),
      mapper: (json) => ReviewModel.fromJson(json as Map<String, dynamic>),
    );
  }
}

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  return ReviewRepository(ref.watch(dioProvider));
});
