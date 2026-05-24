import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/service_request_model.dart';
import '../data/service_request_repository.dart';

/// Customer-side: every order the signed-in user has placed, regardless of
/// status. The MyOrdersScreen filter chips (all / active / completed /
/// cancelled) operate on this single list client-side so switching tabs
/// doesn't trigger a network round trip.
final myCustomerOrdersProvider =
    FutureProvider<List<ServiceRequestModel>>((ref) async {
  final repo = ref.watch(serviceRequestRepositoryProvider);
  final result = await repo.listOrders(role: OrderRole.customer);
  return result.when(
    success: (page) => page.items,
    failure: (e) => throw e,
  );
});

/// Professional-side: every order the signed-in professional has been
/// assigned. Used by ProOrderHistoryScreen and as the source for the
/// "current active order" derivation below.
final myProfessionalOrdersProvider =
    FutureProvider<List<ServiceRequestModel>>((ref) async {
  final repo = ref.watch(serviceRequestRepositoryProvider);
  final result = await repo.listOrders(role: OrderRole.professional);
  return result.when(
    success: (page) => page.items,
    failure: (e) => throw e,
  );
});

/// Single order detail by UUID — used by OrderTrackingScreen and any
/// other detail surface. Family-keyed so multiple orders can be observed
/// independently in the same widget tree.
final orderDetailProvider =
    FutureProvider.family<ServiceRequestModel, String>((ref, uuid) async {
  final repo = ref.watch(serviceRequestRepositoryProvider);
  final result = await repo.showOrder(uuid);
  return result.when(
    success: (data) => data,
    failure: (e) => throw e,
  );
});

/// The professional's *current* in-flight order — the first non-final
/// entry in their list, with active statuses prioritised over pending.
/// Returns null when the professional has nothing in progress.
final currentActiveOrderProvider =
    FutureProvider<ServiceRequestModel?>((ref) async {
  final orders = await ref.watch(myProfessionalOrdersProvider.future);
  for (final order in orders) {
    if (order.status.isActive) return order;
  }
  return null;
});

/// Submit a new service request. Returns the created [ServiceRequestModel]
/// on success, or throws the error from the API on failure.
/// Automatically invalidates the customer orders cache so the new order
/// appears in MyOrdersScreen.
Future<ServiceRequestModel> submitServiceRequest(
  WidgetRef ref, {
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
  final repo = ref.read(serviceRequestRepositoryProvider);
  final result = await repo.createServiceRequest(
    professionalId: professionalId,
    title: title,
    description: description,
    categoryId: categoryId,
    subcategoryId: subcategoryId,
    customerLatitude: customerLatitude,
    customerLongitude: customerLongitude,
    customerAddress: customerAddress,
    estimatedPrice: estimatedPrice,
    notes: notes,
    imagePaths: imagePaths,
  );
  return result.when(
    success: (data) {
      // Invalidate customer orders so the new request shows up.
      invalidateOrderCaches(ref);
      return data;
    },
    failure: (e) => throw e,
  );
}

/// Invalidate every order-related cache after a mutation (accept,
/// reject, status update, cancel) so the next watcher refetches.
/// Accepts [WidgetRef] so widgets can call it directly from event
/// handlers without needing to reach for the read-only [Ref].
void invalidateOrderCaches(WidgetRef ref, {String? affectedUuid}) {
  ref.invalidate(myCustomerOrdersProvider);
  ref.invalidate(myProfessionalOrdersProvider);
  ref.invalidate(currentActiveOrderProvider);
  if (affectedUuid != null) {
    ref.invalidate(orderDetailProvider(affectedUuid));
  }
}
