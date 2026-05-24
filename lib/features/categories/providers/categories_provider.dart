import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/category_data.dart';

/// Mock detail provider kept around until the professional detail
/// screen is wired to the real `/professionals/{id}` endpoint. The
/// list/filter providers that used to live here moved to
/// `features/professionals/providers/professional_provider.dart` once
/// the listing screens went live against the API.
final professionalDetailProvider =
    FutureProvider.family<ProfessionalDetail, String>((ref, id) async {
  await Future.delayed(const Duration(milliseconds: 400));
  return mockProfessionalDetail(id);
});
