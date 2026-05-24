import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_state.dart';
import '../data/professional_profile_model.dart';
import '../data/professional_profile_repository.dart';

/// Manages the professional profile state for the current user.
///
/// Fetches the profile on build and exposes methods for updating,
/// toggling availability, and managing gallery images.
class ProfessionalProfileNotifier
    extends AsyncNotifier<ProfessionalProfile?> {
  ProfessionalProfileRepository get _repo =>
      ref.read(professionalProfileRepositoryProvider);

  @override
  Future<ProfessionalProfile?> build() async {
    // Only fetch if the user is a professional.
    final user = ref.watch(authStateProvider).currentUser;
    if (user == null || !user.isProfessional) return null;

    final result = await _repo.getProfile();
    return result.when(
      success: (profile) => profile,
      failure: (_) => null,
    );
  }

  /// Refreshes the profile from the server.
  Future<void> refresh() async {
    state = const AsyncLoading();
    final result = await _repo.getProfile();
    state = result.when(
      success: (profile) => AsyncData(profile),
      failure: (e) => AsyncError(e, StackTrace.current),
    );
  }

  /// Updates the professional profile fields.
  Future<bool> updateProfile({
    int? categoryId,
    int? subcategoryId,
    String? customCategory,
    String? bioAr,
    String? bioEn,
    int? experienceYears,
    String? specializationAr,
    String? specializationEn,
    double? workLatitude,
    double? workLongitude,
    String? workAddress,
    int? governorateId,
    bool? isMobile,
  }) async {
    final result = await _repo.updateProfile(
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      customCategory: customCategory,
      bioAr: bioAr,
      bioEn: bioEn,
      experienceYears: experienceYears,
      specializationAr: specializationAr,
      specializationEn: specializationEn,
      workLatitude: workLatitude,
      workLongitude: workLongitude,
      workAddress: workAddress,
      governorateId: governorateId,
      isMobile: isMobile,
    );
    return result.when(
      success: (profile) {
        state = AsyncData(profile);
        return true;
      },
      failure: (e) {
        state = AsyncError(e, StackTrace.current);
        return false;
      },
    );
  }

  /// Toggles availability on/off.
  Future<bool> toggleAvailability() async {
    final current = state.valueOrNull;
    if (current == null) return false;

    final newValue = !current.isAvailable;
    final result = await _repo.updateAvailability(isAvailable: newValue);
    return result.when(
      success: (isAvailable) {
        // Optimistically update the local profile state.
        state = AsyncData(ProfessionalProfile(
          id: current.id,
          user: current.user,
          category: current.category,
          subcategory: current.subcategory,
          customCategory: current.customCategory,
          bioAr: current.bioAr,
          bioEn: current.bioEn,
          experienceYears: current.experienceYears,
          specializationAr: current.specializationAr,
          specializationEn: current.specializationEn,
          workLocation: current.workLocation,
          isAvailable: isAvailable,
          isMobile: current.isMobile,
          avgRating: current.avgRating,
          totalRatings: current.totalRatings,
          completedOrders: current.completedOrders,
          approvalStatus: current.approvalStatus,
          gallery: current.gallery,
          commissionRate: current.commissionRate,
          createdAt: current.createdAt,
        ));
        return true;
      },
      failure: (_) => false,
    );
  }

  /// Uploads a gallery image and appends it to the profile.
  Future<bool> uploadGalleryImage({
    required String filePath,
    String? caption,
  }) async {
    final current = state.valueOrNull;
    if (current == null) return false;

    final result = await _repo.uploadGalleryImage(
      filePath: filePath,
      caption: caption,
      sortOrder: current.gallery.length,
    );
    return result.when(
      success: (image) {
        // Append the new image to the local gallery.
        final updated = List<GalleryImage>.from(current.gallery)..add(image);
        state = AsyncData(ProfessionalProfile(
          id: current.id,
          user: current.user,
          category: current.category,
          subcategory: current.subcategory,
          customCategory: current.customCategory,
          bioAr: current.bioAr,
          bioEn: current.bioEn,
          experienceYears: current.experienceYears,
          specializationAr: current.specializationAr,
          specializationEn: current.specializationEn,
          workLocation: current.workLocation,
          isAvailable: current.isAvailable,
          isMobile: current.isMobile,
          avgRating: current.avgRating,
          totalRatings: current.totalRatings,
          completedOrders: current.completedOrders,
          approvalStatus: current.approvalStatus,
          gallery: updated,
          commissionRate: current.commissionRate,
          createdAt: current.createdAt,
        ));
        return true;
      },
      failure: (_) => false,
    );
  }

  /// Deletes a gallery image by ID and removes it from local state.
  Future<bool> deleteGalleryImage(int imageId) async {
    final current = state.valueOrNull;
    if (current == null) return false;

    final result = await _repo.deleteGalleryImage(imageId);
    return result.when(
      success: (_) {
        final updated =
            current.gallery.where((img) => img.id != imageId).toList();
        state = AsyncData(ProfessionalProfile(
          id: current.id,
          user: current.user,
          category: current.category,
          subcategory: current.subcategory,
          customCategory: current.customCategory,
          bioAr: current.bioAr,
          bioEn: current.bioEn,
          experienceYears: current.experienceYears,
          specializationAr: current.specializationAr,
          specializationEn: current.specializationEn,
          workLocation: current.workLocation,
          isAvailable: current.isAvailable,
          isMobile: current.isMobile,
          avgRating: current.avgRating,
          totalRatings: current.totalRatings,
          completedOrders: current.completedOrders,
          approvalStatus: current.approvalStatus,
          gallery: updated,
          commissionRate: current.commissionRate,
          createdAt: current.createdAt,
        ));
        return true;
      },
      failure: (_) => false,
    );
  }
}

final professionalProfileProvider = AsyncNotifierProvider<
    ProfessionalProfileNotifier, ProfessionalProfile?>(
  ProfessionalProfileNotifier.new,
);

/// Provider for the professional registration flow (one-shot, not cached).
class ProfessionalRegistrationNotifier extends AsyncNotifier<void> {
  ProfessionalProfileRepository get _repo =>
      ref.read(professionalProfileRepositoryProvider);

  @override
  Future<void> build() async {}

  Future<ProfessionalProfile?> register({
    required int categoryId,
    required int subcategoryId,
    String? customCategory,
    String? bioAr,
    String? bioEn,
    required int experienceYears,
    String? specializationAr,
    String? specializationEn,
    required double workLatitude,
    required double workLongitude,
    required String workAddress,
    required int governorateId,
    bool isMobile = true,
  }) async {
    state = const AsyncLoading();
    final result = await _repo.register(
      categoryId: categoryId,
      subcategoryId: subcategoryId,
      customCategory: customCategory,
      bioAr: bioAr,
      bioEn: bioEn,
      experienceYears: experienceYears,
      specializationAr: specializationAr,
      specializationEn: specializationEn,
      workLatitude: workLatitude,
      workLongitude: workLongitude,
      workAddress: workAddress,
      governorateId: governorateId,
      isMobile: isMobile,
    );
    return result.when(
      success: (profile) {
        state = const AsyncData(null);
        // Invalidate the profile provider so it re-fetches.
        ref.invalidate(professionalProfileProvider);
        return profile;
      },
      failure: (e) {
        state = AsyncError(e, StackTrace.current);
        return null;
      },
    );
  }
}

final professionalRegistrationProvider =
    AsyncNotifierProvider<ProfessionalRegistrationNotifier, void>(
  ProfessionalRegistrationNotifier.new,
);
