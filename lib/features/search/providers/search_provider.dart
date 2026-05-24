import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/search_result_model.dart';
import '../data/search_repository.dart';

// ─── Search Type Filter ─────────────────────────────────────────────

enum SearchType {
  all('all'),
  professionals('professionals'),
  stores('stores'),
  products('products'),
  skills('skills');

  const SearchType(this.apiValue);
  final String apiValue;
}

// ─── Query State ────────────────────────────────────────────────────

final searchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

final searchTypeProvider =
    StateProvider.autoDispose<SearchType>((ref) => SearchType.all);

// ─── Debounced Query (300ms) ────────────────────────────────────────

/// Emits the current query string only after 300ms of inactivity.
/// Each new keystroke rebuilds this provider, cancelling the previous
/// `Future.delayed` so only the final value propagates downstream.
final _debouncedQueryProvider =
    FutureProvider.autoDispose<String>((ref) async {
  final query = ref.watch(searchQueryProvider);
  await Future.delayed(const Duration(milliseconds: 300));
  return query;
});

// ─── Search Results ─────────────────────────────────────────────────

/// Fetches search results from the API after the debounced query settles.
/// Returns `null` when the query is empty.
final searchResultsProvider =
    FutureProvider.autoDispose<SearchResponse?>((ref) async {
  final query = await ref.watch(_debouncedQueryProvider.future);
  final type = ref.watch(searchTypeProvider);

  if (query.trim().isEmpty) return null;

  final repo = ref.read(searchRepositoryProvider);
  final result = await repo.search(
    query: query.trim(),
    type: type.apiValue,
  );

  return result.when(
    success: (data) => data,
    failure: (error) => throw error,
  );
});
