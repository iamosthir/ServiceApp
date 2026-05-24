import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/ticket_model.dart';
import '../data/support_repository.dart';

// ─── Ticket List State ──────────────────────────────────────────────

class TicketListState {
  final List<TicketModel> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool isLoadingMore;

  const TicketListState({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.isLoadingMore = false,
  });

  bool get hasNextPage => currentPage < lastPage;

  TicketListState copyWith({
    List<TicketModel>? items,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? isLoadingMore,
  }) {
    return TicketListState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

// ─── Ticket List Notifier ───────────────────────────────────────────

class TicketListNotifier extends AutoDisposeAsyncNotifier<TicketListState> {
  @override
  Future<TicketListState> build() => _fetchPage(page: 1);

  Future<TicketListState> _fetchPage({required int page}) async {
    final repo = ref.read(supportRepositoryProvider);
    final result = await repo.listTickets(page: page);
    return result.when(
      success: (resp) => TicketListState(
        items: resp.tickets,
        currentPage: resp.meta.currentPage,
        lastPage: resp.meta.lastPage,
        total: resp.meta.total,
      ),
      failure: (error) => throw error,
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.isLoadingMore || !current.hasNextPage) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));

    final repo = ref.read(supportRepositoryProvider);
    final result = await repo.listTickets(page: current.currentPage + 1);

    result.when(
      success: (resp) {
        state = AsyncData(current.copyWith(
          items: [...current.items, ...resp.tickets],
          currentPage: resp.meta.currentPage,
          lastPage: resp.meta.lastPage,
          total: resp.meta.total,
          isLoadingMore: false,
        ));
      },
      failure: (_) {
        state = AsyncData(current.copyWith(isLoadingMore: false));
      },
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchPage(page: 1));
  }
}

final ticketListProvider =
    AutoDisposeAsyncNotifierProvider<TicketListNotifier, TicketListState>(
  TicketListNotifier.new,
);

// ─── Ticket Detail ──────────────────────────────────────────────────

class TicketDetailNotifier
    extends AutoDisposeFamilyAsyncNotifier<TicketModel, String> {
  @override
  Future<TicketModel> build(String arg) async {
    final repo = ref.read(supportRepositoryProvider);
    final result = await repo.getTicket(arg);
    return result.when(
      success: (ticket) => ticket,
      failure: (error) => throw error,
    );
  }

  /// Send a reply and append it to the local replies list.
  Future<bool> sendReply(String body) async {
    final current = state.valueOrNull;
    if (current == null) return false;

    final repo = ref.read(supportRepositoryProvider);
    final result = await repo.replyToTicket(uuid: arg, body: body);

    return result.when(
      success: (reply) {
        state = AsyncData(current.copyWith(
          replies: [...current.replies, reply],
        ));
        return true;
      },
      failure: (_) => false,
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => build(arg));
  }
}

final ticketDetailProvider = AutoDisposeAsyncNotifierProvider.family<
    TicketDetailNotifier, TicketModel, String>(
  TicketDetailNotifier.new,
);

// ─── Create Ticket ──────────────────────────────────────────────────

/// One-shot function to create a support ticket. Returns the created
/// ticket on success, null on failure.
Future<TicketModel?> createTicket(
  WidgetRef ref, {
  required String subject,
  required String description,
  required String priority,
  int? serviceRequestId,
}) async {
  final repo = ref.read(supportRepositoryProvider);
  final result = await repo.createTicket(
    subject: subject,
    description: description,
    priority: priority,
    serviceRequestId: serviceRequestId,
  );
  return result.when(
    success: (ticket) {
      ref.invalidate(ticketListProvider);
      return ticket;
    },
    failure: (_) => null,
  );
}
