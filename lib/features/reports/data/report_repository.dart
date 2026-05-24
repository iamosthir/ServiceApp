import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/base_repository.dart';
import '../../../core/models/api_response.dart';

/// Reportable entity types supported by the API.
enum ReportableType {
  user('user'),
  review('review'),
  product('product'),
  store('store');

  const ReportableType(this.apiValue);
  final String apiValue;
}

/// Reason categories for a report.
enum ReportReason {
  spam('spam'),
  inappropriate('inappropriate'),
  fraud('fraud'),
  harassment('harassment'),
  other('other');

  const ReportReason(this.apiValue);
  final String apiValue;
}

class ReportRepository extends BaseRepository {
  ReportRepository(super.dio);

  /// `POST /reports` — submit a report against an entity.
  Future<Result<void>> submitReport({
    required ReportableType reportableType,
    required int reportableId,
    required ReportReason reason,
    String? description,
  }) {
    return post<void>(
      ApiEndpoints.reports.create,
      data: {
        'reportable_type': reportableType.apiValue,
        'reportable_id': reportableId,
        'reason': reason.apiValue,
        if (description != null && description.isNotEmpty)
          'description': description,
      },
      mapper: (_) {},
    );
  }
}

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepository(ref.watch(dioProvider));
});
