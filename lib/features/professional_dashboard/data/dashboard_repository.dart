import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/api_response.dart';
import '../../service_requests/data/models/order_status.dart';
import '../../service_requests/data/models/service_request_model.dart';
import '../../service_requests/data/service_request_repository.dart';

/// Thin façade over [ServiceRequestRepository] that exposes the
/// professional-dashboard slice of order management. Keeps the dashboard
/// feature's providers from reaching across into the service_requests
/// repository directly, and gives us one place to add dashboard-only
/// concerns later (e.g. earnings rollups, scheduled jobs).
class DashboardRepository {
  DashboardRepository(this._serviceRequests);

  final ServiceRequestRepository _serviceRequests;

  /// Pending requests that the signed-in professional can still accept.
  /// Drives the "Incoming Requests" list on the dashboard home screen.
  Future<Result<ServiceRequestsPage>> fetchIncomingRequests({
    int perPage = 15,
  }) {
    return _serviceRequests.listOrders(
      role: OrderRole.professional,
      status: OrderStatus.pending,
      perPage: perPage,
    );
  }

  /// Every order the professional has ever been assigned, regardless
  /// of status. The history screen filters this client-side into
  /// completed / cancelled buckets.
  Future<Result<ServiceRequestsPage>> fetchAllProfessionalOrders({
    int perPage = 15,
  }) {
    return _serviceRequests.listOrders(
      role: OrderRole.professional,
      perPage: perPage,
    );
  }

  Future<Result<ServiceRequestModel>> acceptIncoming(String uuid) =>
      _serviceRequests.acceptOrder(uuid);

  Future<Result<ServiceRequestModel>> rejectIncoming({
    required String uuid,
    required String reason,
  }) =>
      _serviceRequests.rejectOrder(uuid: uuid, reason: reason);
}

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) {
  final serviceRequests = ref.watch(serviceRequestRepositoryProvider);
  return DashboardRepository(serviceRequests);
});
