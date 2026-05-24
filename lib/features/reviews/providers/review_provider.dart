import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/review_model.dart';
import '../data/review_repository.dart';

/// Submits a review for a completed service request.
/// Returns the created [ReviewModel] on success, throws on failure.
final submitReviewProvider =
    AutoDisposeFutureProvider.family<ReviewModel, SubmitReviewParams>(
  (ref, params) async {
    final repo = ref.watch(reviewRepositoryProvider);
    final result = await repo.createReview(
      serviceRequestUuid: params.serviceRequestUuid,
      rating: params.rating,
      comment: params.comment,
    );
    return result.when(
      success: (review) => review,
      failure: (error) => throw error,
    );
  },
);

class SubmitReviewParams {
  final String serviceRequestUuid;
  final int rating;
  final String? comment;

  const SubmitReviewParams({
    required this.serviceRequestUuid,
    required this.rating,
    this.comment,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubmitReviewParams &&
          serviceRequestUuid == other.serviceRequestUuid &&
          rating == other.rating &&
          comment == other.comment;

  @override
  int get hashCode => Object.hash(serviceRequestUuid, rating, comment);
}
