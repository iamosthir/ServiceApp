import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../service_requests/data/models/service_request_model.dart';
import '../data/dashboard_repository.dart';

/// Pending service requests waiting for the signed-in professional to
/// accept or reject. Drives the IncomingRequestsList on the professional
/// dashboard. Refreshed by `ref.invalidate(incomingRequestsProvider)` after
/// any accept/reject mutation.
final incomingRequestsProvider =
    FutureProvider<List<ServiceRequestModel>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  final result = await repo.fetchIncomingRequests();
  return result.when(
    success: (page) => page.items,
    failure: (e) => throw e,
  );
});

/// Convenience count for the badge next to "Incoming Requests" in the
/// dashboard header — derived so the badge stays in sync with the list
/// without an extra fetch.
final incomingRequestsCountProvider = Provider<int>((ref) {
  final async = ref.watch(incomingRequestsProvider);
  return async.maybeWhen(
    data: (items) => items.length,
    orElse: () => 0,
  );
});
