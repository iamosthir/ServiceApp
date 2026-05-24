import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../../categories/data/models/category_model.dart';
import '../../categories/providers/category_provider.dart';
import '../data/professional_repository.dart';
import '../data/models/professional_model.dart';

// ─── Filter / sort state ─────────────────────────────────────────────
//
// These were previously colocated with the mock provider in
// features/categories/providers/categories_provider.dart. They live in
// the professionals feature now because every screen that consumes them
// is about professionals, and the filter sheet rebinds against this
// path.

enum SortMode { nearest, topRated }

enum ExperienceBand { any, oneToThree, threeToFive, fivePlus, tenPlus }

class ProfessionalFilters {
  final double maxDistanceKm;
  final int minRating; // 0 = any, otherwise 3, 4, 5
  final bool availableNow;
  final bool mobileService;
  final ExperienceBand experience;

  const ProfessionalFilters({
    this.maxDistanceKm = 20,
    this.minRating = 4,
    this.availableNow = true,
    this.mobileService = false,
    this.experience = ExperienceBand.any,
  });

  ProfessionalFilters copyWith({
    double? maxDistanceKm,
    int? minRating,
    bool? availableNow,
    bool? mobileService,
    ExperienceBand? experience,
  }) =>
      ProfessionalFilters(
        maxDistanceKm: maxDistanceKm ?? this.maxDistanceKm,
        minRating: minRating ?? this.minRating,
        availableNow: availableNow ?? this.availableNow,
        mobileService: mobileService ?? this.mobileService,
        experience: experience ?? this.experience,
      );

  static const ProfessionalFilters initial = ProfessionalFilters();

  int get activeCount {
    var count = 0;
    if (maxDistanceKm != initial.maxDistanceKm) count++;
    if (minRating != 0) count++;
    if (availableNow) count++;
    if (mobileService) count++;
    if (experience != ExperienceBand.any) count++;
    return count;
  }
}

final professionalSortProvider =
    StateProvider<SortMode>((ref) => SortMode.nearest);

final professionalFiltersProvider =
    StateProvider<ProfessionalFilters>((ref) => ProfessionalFilters.initial);

/// Free-text query bound to the professionals list search field. Held
/// outside [ProfessionalListArgs] so keystrokes (once debounced by the
/// UI) don't spin up a new Riverpod family instance each time.
final professionalQueryProvider = StateProvider<String>((ref) => '');

// ─── Paginated list ──────────────────────────────────────────────────

/// Args used as a Riverpod family key for [professionalListProvider].
/// `categorySlug` and `subcategorySlug` are optional so the same
/// notifier can drive a "show every professional" screen later.
class ProfessionalListArgs {
  final String? categorySlug;
  final String? subcategorySlug;

  const ProfessionalListArgs({
    this.categorySlug,
    this.subcategorySlug,
  });

  @override
  bool operator ==(Object other) =>
      other is ProfessionalListArgs &&
      other.categorySlug == categorySlug &&
      other.subcategorySlug == subcategorySlug;

  @override
  int get hashCode => Object.hash(categorySlug, subcategorySlug);
}

/// Snapshot of one page-fetch cycle. We keep the whole accumulated list
/// here instead of overwriting on every refetch so infinite scroll can
/// append without losing earlier items.
class ProfessionalListState {
  final List<ProfessionalModel> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool isLoadingMore;

  const ProfessionalListState({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.isLoadingMore = false,
  });

  bool get hasNextPage => currentPage < lastPage;

  ProfessionalListState copyWith({
    List<ProfessionalModel>? items,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? isLoadingMore,
  }) {
    return ProfessionalListState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

/// AsyncNotifier that drives the professionals list screen.
///
/// `build` resolves the category/subcategory slug to ids via
/// [categoryDetailProvider] (cached), then fetches page 1 with the
/// current filters and sort. Whenever filter or sort state changes
/// build re-runs and the screen receives a fresh first page.
///
/// `loadMore` appends the next page without invalidating the existing
/// items, so the user sees the list grow.
class ProfessionalListNotifier extends AutoDisposeFamilyAsyncNotifier<
    ProfessionalListState, ProfessionalListArgs> {
  @override
  Future<ProfessionalListState> build(ProfessionalListArgs arg) async {
    final filters = ref.watch(professionalFiltersProvider);
    final sort = ref.watch(professionalSortProvider);
    final query = ref.watch(professionalQueryProvider);

    final ids = await _resolveCategoryIds(arg);
    final page = await _fetchPage(
      page: 1,
      filters: filters,
      sort: sort,
      query: query,
      categoryId: ids.categoryId,
      subcategoryId: ids.subcategoryId,
    );
    return page;
  }

  /// Append the next page. No-ops if a load is already in flight or
  /// there are no more pages.
  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null) return;
    if (current.isLoadingMore) return;
    if (!current.hasNextPage) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));

    final filters = ref.read(professionalFiltersProvider);
    final sort = ref.read(professionalSortProvider);
    final query = ref.read(professionalQueryProvider);

    try {
      final ids = await _resolveCategoryIds(arg);
      final page = await _fetchPage(
        page: current.currentPage + 1,
        filters: filters,
        sort: sort,
        query: query,
        categoryId: ids.categoryId,
        subcategoryId: ids.subcategoryId,
      );
      state = AsyncData(
        ProfessionalListState(
          items: [...current.items, ...page.items],
          currentPage: page.currentPage,
          lastPage: page.lastPage,
          total: page.total,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      // Swallow and clear the spinner — the user can scroll again to
      // retry. Surfacing an error mid-scroll would unmount the list.
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }

  Future<ProfessionalListState> _fetchPage({
    required int page,
    required ProfessionalFilters filters,
    required SortMode sort,
    required String query,
    required int? categoryId,
    required int? subcategoryId,
  }) async {
    final repo = ref.read(professionalRepositoryProvider);
    final user = ref.read(authStateProvider).currentUser;

    final wantsDistanceSort = sort == SortMode.nearest;
    // sort_by=distance only makes sense when we can pass coordinates.
    // Fall back to the API default when the user has no saved location.
    final hasLocation = user?.latitude != null && user?.longitude != null;
    final sortParam = wantsDistanceSort && hasLocation
        ? 'distance'
        : (sort == SortMode.topRated ? 'rating' : null);

    final trimmedQuery = query.trim();
    final result = await repo.list(
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      minRating: filters.minRating > 0 ? filters.minRating : null,
      isAvailable: filters.availableNow ? true : null,
      isMobile: filters.mobileService ? true : null,
      sortBy: sortParam,
      lat: hasLocation ? user!.latitude : null,
      lng: hasLocation ? user!.longitude : null,
      radius: hasLocation && wantsDistanceSort ? filters.maxDistanceKm : null,
      q: trimmedQuery.isEmpty ? null : trimmedQuery,
      page: page,
      perPage: 15,
    );

    return result.when(
      success: (paged) => ProfessionalListState(
        items: _filterByExperience(paged.data, filters.experience),
        currentPage: paged.meta.currentPage,
        lastPage: paged.meta.lastPage,
        total: paged.meta.total,
      ),
      failure: (e) => throw e,
    );
  }

  /// The API has no `experience_years` filter, so we apply the band
  /// client-side. Items with no recorded experience pass the `any`
  /// filter and are dropped from every other band.
  List<ProfessionalModel> _filterByExperience(
    List<ProfessionalModel> items,
    ExperienceBand band,
  ) {
    if (band == ExperienceBand.any) return items;
    return items.where((p) {
      final years = p.experienceYears;
      if (years == null) return false;
      switch (band) {
        case ExperienceBand.any:
          return true;
        case ExperienceBand.oneToThree:
          return years >= 1 && years <= 3;
        case ExperienceBand.threeToFive:
          return years >= 3 && years <= 5;
        case ExperienceBand.fivePlus:
          return years >= 5;
        case ExperienceBand.tenPlus:
          return years >= 10;
      }
    }).toList();
  }

  Future<_CategoryIds> _resolveCategoryIds(ProfessionalListArgs arg) async {
    if (arg.categorySlug == null) return const _CategoryIds();

    final detail =
        await ref.watch(categoryDetailProvider(arg.categorySlug!).future);

    int? subcategoryId;
    if (arg.subcategorySlug != null) {
      for (final child in detail.children) {
        if (child.slug == arg.subcategorySlug) {
          subcategoryId = child.id;
          break;
        }
      }
    }
    return _CategoryIds(
      categoryId: detail.category.id,
      subcategoryId: subcategoryId,
    );
  }
}

class _CategoryIds {
  final int? categoryId;
  final int? subcategoryId;
  const _CategoryIds({this.categoryId, this.subcategoryId});
}

final professionalListProvider = AutoDisposeAsyncNotifierProvider.family<
    ProfessionalListNotifier,
    ProfessionalListState,
    ProfessionalListArgs>(ProfessionalListNotifier.new);

/// Lightweight "top professionals in this category" rail used at the
/// bottom of the subcategory list screen. Hits `/categories/{slug}/
/// professionals` with `per_page=4` so we don't pay for a full page.
final topProfessionalsByCategoryProvider =
    FutureProvider.family<List<ProfessionalModel>, String>((ref, slug) async {
  final repo = ref.watch(professionalRepositoryProvider);
  final result = await repo.byCategorySlug(slug: slug, perPage: 4);
  return result.when(
    success: (paged) => paged.data,
    failure: (_) => const <ProfessionalModel>[],
  );
});

/// Re-exported here so consumers of the professionals provider don't
/// have to reach into the categories feature for the model.
typedef CategoryDetailModel = CategoryDetail;

/// Real API-backed provider for `GET /professionals/{id}`.
/// Used by RequestServiceScreen and anywhere else that needs the full
/// professional profile by numeric ID.
final professionalDetailApiProvider =
    FutureProvider.family<ProfessionalModel, String>((ref, id) async {
  final repo = ref.watch(professionalRepositoryProvider);
  final result = await repo.detail(id);
  return result.when(
    success: (data) => data,
    failure: (e) => throw e,
  );
});
