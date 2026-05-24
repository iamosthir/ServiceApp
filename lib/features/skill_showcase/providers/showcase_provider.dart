import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../data/models/skill_showcase_model.dart';
import '../data/showcase_repository.dart';

// ─── Filter state for the showcases list ──────────────────────────────

final showcaseCategoryFilterProvider = StateProvider<int?>((ref) => null);
final showcaseSearchProvider = StateProvider<String>((ref) => '');

// ─── Showcases list (paginated, infinite scroll) ──────────────────────

class ShowcaseListState {
  final List<SkillShowcaseModel> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool isLoadingMore;

  const ShowcaseListState({
    this.items = const [],
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.isLoadingMore = false,
  });

  bool get hasNextPage => currentPage < lastPage;

  ShowcaseListState copyWith({
    List<SkillShowcaseModel>? items,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? isLoadingMore,
  }) {
    return ShowcaseListState(
      items: items ?? this.items,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      total: total ?? this.total,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class ShowcaseListNotifier
    extends AutoDisposeAsyncNotifier<ShowcaseListState> {
  @override
  Future<ShowcaseListState> build() async {
    final categoryId = ref.watch(showcaseCategoryFilterProvider);
    final search = ref.watch(showcaseSearchProvider);
    return _fetchPage(
      page: 1,
      categoryId: categoryId,
      search: search,
    );
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null) return;
    if (current.isLoadingMore) return;
    if (!current.hasNextPage) return;

    state = AsyncData(current.copyWith(isLoadingMore: true));

    final categoryId = ref.read(showcaseCategoryFilterProvider);
    final search = ref.read(showcaseSearchProvider);
    try {
      final next = await _fetchPage(
        page: current.currentPage + 1,
        categoryId: categoryId,
        search: search,
      );
      state = AsyncData(
        ShowcaseListState(
          items: [...current.items, ...next.items],
          currentPage: next.currentPage,
          lastPage: next.lastPage,
          total: next.total,
          isLoadingMore: false,
        ),
      );
    } catch (_) {
      state = AsyncData(current.copyWith(isLoadingMore: false));
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<ShowcaseListState> _fetchPage({
    required int page,
    int? categoryId,
    String? search,
  }) async {
    final repo = ref.read(showcaseRepositoryProvider);
    final result = await repo.listShowcases(
      categoryId: categoryId,
      search: (search != null && search.isNotEmpty) ? search : null,
      page: page,
      perPage: 15,
    );
    return result.when(
      success: (paged) => ShowcaseListState(
        items: paged.data,
        currentPage: paged.meta.currentPage,
        lastPage: paged.meta.lastPage,
        total: paged.meta.total,
      ),
      failure: (e) => throw e,
    );
  }
}

final showcaseListProvider =
    AutoDisposeAsyncNotifierProvider<ShowcaseListNotifier, ShowcaseListState>(
  ShowcaseListNotifier.new,
);

// ─── Showcase detail ──────────────────────────────────────────────────

/// `GET /skill-showcases/{id}` — full detail with images.
final showcaseDetailProvider = AutoDisposeFutureProvider.family<
    SkillShowcaseModel, String>((ref, id) async {
  final repo = ref.watch(showcaseRepositoryProvider);
  final result = await repo.showShowcase(id);
  return result.when(
    success: (data) => data,
    failure: (e) => throw e,
  );
});

// ─── Create showcase ──────────────────────────────────────────────────

class CreateShowcaseInput {
  final String titleAr;
  final String? titleEn;
  final String descriptionAr;
  final String? descriptionEn;
  final String? technicalDetails;
  final int? categoryId;
  final List<String> imagePaths;

  const CreateShowcaseInput({
    required this.titleAr,
    this.titleEn,
    required this.descriptionAr,
    this.descriptionEn,
    this.technicalDetails,
    this.categoryId,
    this.imagePaths = const [],
  });
}

class CreateShowcaseNotifier
    extends AutoDisposeAsyncNotifier<SkillShowcaseModel?> {
  @override
  Future<SkillShowcaseModel?> build() async => null;

  Future<SkillShowcaseModel> submit(CreateShowcaseInput input) async {
    state = const AsyncLoading();
    final repo = ref.read(showcaseRepositoryProvider);
    final result = await repo.createShowcase(
      titleAr: input.titleAr,
      titleEn: input.titleEn,
      descriptionAr: input.descriptionAr,
      descriptionEn: input.descriptionEn,
      technicalDetails: input.technicalDetails,
      categoryId: input.categoryId,
      imagePaths: input.imagePaths,
    );
    return result.when(
      success: (showcase) {
        state = AsyncData(showcase);
        ref.invalidate(showcaseListProvider);
        ref.invalidate(featuredShowcasesProvider);
        ref.invalidate(mySkillsProvider);
        return showcase;
      },
      failure: (e) {
        state = AsyncError(e, StackTrace.current);
        throw e;
      },
    );
  }
}

final createShowcaseProvider =
    AutoDisposeAsyncNotifierProvider<CreateShowcaseNotifier,
        SkillShowcaseModel?>(
  CreateShowcaseNotifier.new,
);

// ─── Update showcase ──────────────────────────────────────────────────

class UpdateShowcaseInput {
  final int id;
  final String? titleAr;
  final String? titleEn;
  final String? descriptionAr;
  final String? descriptionEn;
  final String? technicalDetails;
  final int? categoryId;

  const UpdateShowcaseInput({
    required this.id,
    this.titleAr,
    this.titleEn,
    this.descriptionAr,
    this.descriptionEn,
    this.technicalDetails,
    this.categoryId,
  });
}

class UpdateShowcaseNotifier
    extends AutoDisposeAsyncNotifier<SkillShowcaseModel?> {
  @override
  Future<SkillShowcaseModel?> build() async => null;

  Future<SkillShowcaseModel> submit(UpdateShowcaseInput input) async {
    state = const AsyncLoading();
    final repo = ref.read(showcaseRepositoryProvider);
    final result = await repo.updateShowcase(
      id: input.id,
      titleAr: input.titleAr,
      titleEn: input.titleEn,
      descriptionAr: input.descriptionAr,
      descriptionEn: input.descriptionEn,
      technicalDetails: input.technicalDetails,
      categoryId: input.categoryId,
    );
    return result.when(
      success: (showcase) {
        state = AsyncData(showcase);
        ref.invalidate(showcaseListProvider);
        ref.invalidate(featuredShowcasesProvider);
        ref.invalidate(mySkillsProvider);
        ref.invalidate(showcaseDetailProvider(showcase.id.toString()));
        return showcase;
      },
      failure: (e) {
        state = AsyncError(e, StackTrace.current);
        throw e;
      },
    );
  }
}

final updateShowcaseProvider =
    AutoDisposeAsyncNotifierProvider<UpdateShowcaseNotifier,
        SkillShowcaseModel?>(
  UpdateShowcaseNotifier.new,
);

// ─── My skill showcases (owner-filtered) ──────────────────────────────
//
// The Hirfli API doesn't expose a `mine=1` filter for skill showcases,
// so we fetch the first few pages of `/skill-showcases` and filter
// client-side by `user.id == authUser.id`. 50 per page × a few pages
// is enough for the typical individual creator.

/// Selected category ID for filtering the user's own skills list.
/// `null` = show all.
final mySkillsCategoryFilterProvider = StateProvider<int?>((ref) => null);

class MySkillsNotifier
    extends AutoDisposeAsyncNotifier<List<SkillShowcaseModel>> {
  @override
  Future<List<SkillShowcaseModel>> build() async {
    final auth = ref.watch(authStateProvider);
    final user = auth.currentUser;
    if (user == null) return const [];
    final userId = user.idAsInt;
    if (userId == null) return const [];

    final repo = ref.read(showcaseRepositoryProvider);
    // Pull enough rows to catch every skill the user owns.
    final result = await repo.listShowcases(perPage: 50, page: 1);
    return result.when(
      success: (paged) =>
          paged.data.where((s) => s.user?.id == userId).toList(),
      failure: (e) => throw e,
    );
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  Future<void> delete(int showcaseId) async {
    final repo = ref.read(showcaseRepositoryProvider);
    final result = await repo.deleteShowcase(showcaseId);
    result.when(
      success: (_) {
        final current = state.valueOrNull ?? const <SkillShowcaseModel>[];
        state = AsyncData(
          current.where((s) => s.id != showcaseId).toList(),
        );
        ref.invalidate(showcaseListProvider);
        ref.invalidate(featuredShowcasesProvider);
      },
      failure: (e) => throw e,
    );
  }
}

final mySkillsProvider = AutoDisposeAsyncNotifierProvider<MySkillsNotifier,
    List<SkillShowcaseModel>>(MySkillsNotifier.new);

/// Client-side category filter on top of [mySkillsProvider].
final filteredMySkillsProvider =
    AutoDisposeProvider<AsyncValue<List<SkillShowcaseModel>>>((ref) {
  final categoryId = ref.watch(mySkillsCategoryFilterProvider);
  final skillsAsync = ref.watch(mySkillsProvider);
  return skillsAsync.whenData((skills) {
    if (categoryId == null) return skills;
    return skills.where((s) => s.category?.id == categoryId).toList();
  });
});

/// Distinct categories present on the user's own showcases — used to
/// populate the filter bottom sheet so users only see categories that
/// actually match one of their skills.
final mySkillsCategoriesProvider = AutoDisposeProvider<List<int>>((ref) {
  final skills = ref.watch(mySkillsProvider).valueOrNull ?? const [];
  final seen = <int>{};
  final ordered = <int>[];
  for (final s in skills) {
    final catId = s.category?.id;
    if (catId != null && seen.add(catId)) ordered.add(catId);
  }
  return ordered;
});

// ─── Featured showcases for home screen ───────────────────────────────

/// A lightweight provider that fetches the first page of showcases for
/// the home screen's featured skills section.
final featuredShowcasesProvider =
    AutoDisposeFutureProvider<List<SkillShowcaseModel>>((ref) async {
  final repo = ref.watch(showcaseRepositoryProvider);
  final result = await repo.listShowcases(perPage: 6, page: 1);
  return result.when(
    success: (paged) => paged.data,
    failure: (e) => throw e,
  );
});
