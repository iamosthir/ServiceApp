import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/block_repository.dart';

// ─── Blocked Users List State ───────────────────────────────────────

class BlockedUsersListState {
  final List<BlockedUserModel> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool isLoadingMore;

  const BlockedUsersListState({
    required this.items,
    required this.currentPage,
    required this.lastPage,
    required this.total,
    this.isLoadingMore = false,
  });

  bool get hasNextPage => currentPage < lastPage;

  BlockedUsersListState copyWith({
    List<BlockedUserModel>? items,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? isLoadingMore,
  }) {
    return BlockedUsersListState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

// ─── Blocked Users List Notifier ────────────────────────────────────

class BlockedUsersListNotifier
    extends AutoDisposeAsyncNotifier<BlockedUsersListState> {
  @override
  Future<BlockedUsersListState> build() => _fetchPage(page: 1);

  Future<BlockedUsersListState> _fetchPage({required int page}) async {
    final repo = ref.read(blockRepositoryProvider);
    final result = await repo.listBlocks(page: page);
    return result.when(
      success: (resp) => BlockedUsersListState(
        items: resp.blocks,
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

    final repo = ref.read(blockRepositoryProvider);
    final result = await repo.listBlocks(page: current.currentPage + 1);

    result.when(
      success: (resp) {
        state = AsyncData(current.copyWith(
          items: [...current.items, ...resp.blocks],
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

  /// Unblock a user — optimistic removal with rollback on failure.
  Future<bool> unblockUser(int userId) async {
    final current = state.valueOrNull;
    if (current == null) return false;

    // Optimistic removal
    final removedItem = current.items.where((b) => b.userId == userId).firstOrNull;
    state = AsyncData(current.copyWith(
      items: current.items.where((b) => b.userId != userId).toList(),
      total: (current.total - 1).clamp(0, current.total),
    ));

    final repo = ref.read(blockRepositoryProvider);
    final result = await repo.unblockUser(userId);

    return result.when(
      success: (_) => true,
      failure: (_) {
        // Revert on failure
        if (removedItem != null) {
          final reverted = state.valueOrNull;
          if (reverted != null) {
            state = AsyncData(reverted.copyWith(
              items: [...reverted.items, removedItem],
              total: reverted.total + 1,
            ));
          }
        }
        return false;
      },
    );
  }
}

final blockedUsersListProvider = AutoDisposeAsyncNotifierProvider<
    BlockedUsersListNotifier, BlockedUsersListState>(
  BlockedUsersListNotifier.new,
);

// ─── Block User Action ──────────────────────────────────────────────

/// One-shot provider to block a user. Returns true on success.
Future<bool> blockUser(WidgetRef ref, int userId) async {
  final repo = ref.read(blockRepositoryProvider);
  final result = await repo.blockUser(userId);
  return result.when(
    success: (_) {
      // Invalidate the blocked users list so it refetches.
      ref.invalidate(blockedUsersListProvider);
      return true;
    },
    failure: (_) => false,
  );
}
