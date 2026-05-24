// `professional_profiles + user` rows come back in the same shape from
// every endpoint that returns a list of professionals (home feed,
// /professionals, /professionals/nearby, /categories/{slug}/professionals).
// We keep the canonical model in the home feature where it was first
// added and re-export it here so callers in the professionals feature
// can import a path that matches their own folder.
export '../../../home/data/models/nearby_professional_model.dart'
    show NearbyProfessionalModel, ProfessionalUser, WorkLocation;

import '../../../home/data/models/nearby_professional_model.dart';

/// Alias kept for clarity at call sites — the underlying type is the
/// same [NearbyProfessionalModel] used everywhere else.
typedef ProfessionalModel = NearbyProfessionalModel;
