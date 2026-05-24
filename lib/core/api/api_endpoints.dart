/// Single source of truth for every API path used in the app.
///
/// Conventions:
///   - All values are relative to [ApiConfig.baseUrl] — never include
///     the domain or the `/api/v1` prefix here.
///   - Static getters for fixed paths.
///   - Static methods for parameterised paths (`{slug}`, `{uuid}`, etc.).
///   - One nested module class per backend module to keep call sites
///     self-documenting: `ApiEndpoints.auth.login`, `ApiEndpoints.tracking.update(uuid)`.
class ApiEndpoints {
  ApiEndpoints._();

  static const AuthEndpoints auth = AuthEndpoints();
  static const HomeEndpoints home = HomeEndpoints();
  static const CategoryEndpoints categories = CategoryEndpoints();
  static const ProfessionalEndpoints professionals = ProfessionalEndpoints();
  static const ServiceRequestEndpoints serviceRequests =
      ServiceRequestEndpoints();
  static const TrackingEndpoints tracking = TrackingEndpoints();
  static const ConversationEndpoints conversations = ConversationEndpoints();
  static const MessageEndpoints messages = MessageEndpoints();
  static const ReviewEndpoints reviews = ReviewEndpoints();
  static const SkillShowcaseEndpoints skillShowcases = SkillShowcaseEndpoints();
  static const StoreEndpoints stores = StoreEndpoints();
  static const ProductEndpoints products = ProductEndpoints();
  static const FavoriteEndpoints favorites = FavoriteEndpoints();
  static const NotificationEndpoints notifications = NotificationEndpoints();
  static const ReportEndpoints reports = ReportEndpoints();
  static const BlockEndpoints blocks = BlockEndpoints();
  static const SupportTicketEndpoints supportTickets = SupportTicketEndpoints();
  static const SearchEndpoints search = SearchEndpoints();
}

class AuthEndpoints {
  const AuthEndpoints();

  String get register => '/auth/register';
  String get login => '/auth/login';
  String get logout => '/auth/logout';
  String get sendOtp => '/auth/otp/send';
  String get verifyOtp => '/auth/otp/verify';
  String get forgotPassword => '/auth/password/forgot';
  String get resetPassword => '/auth/password/reset';

  String get me => '/auth/me';
  String get updateMe => '/auth/me';
  String get avatar => '/auth/me/avatar';
  String get changePassword => '/auth/me/password';
  /// `POST` to register/refresh, `DELETE` to unregister — both on the
  /// same path, identified by `device_id` in the body.
  String get devices => '/auth/me/devices';
  String get updateLocation => '/auth/me/location';
}

class HomeEndpoints {
  const HomeEndpoints();

  String get index => '/home';
  String get banners => '/banners';
  String get governorates => '/governorates';
}

class CategoryEndpoints {
  const CategoryEndpoints();

  String get list => '/categories';
  String detail(String slug) => '/categories/$slug';
  String subcategories(String slug) => '/categories/$slug/subcategories';
  String professionals(String slug) => '/categories/$slug/professionals';
}

class ProfessionalEndpoints {
  const ProfessionalEndpoints();

  String get list => '/professionals';
  String get nearby => '/professionals/nearby';
  String detail(String id) => '/professionals/$id';
  String reviews(String id) => '/professionals/$id/reviews';

  String get registerAsProfessional => '/professional/register';
  String get myProfile => '/professional/profile';
  String get gallery => '/professional/gallery';
  String galleryItem(String id) => '/professional/gallery/$id';
  String get availability => '/professional/availability';
}

class ServiceRequestEndpoints {
  const ServiceRequestEndpoints();

  String get list => '/service-requests';
  String get create => '/service-requests';
  String detail(String uuid) => '/service-requests/$uuid';
  String accept(String uuid) => '/service-requests/$uuid/accept';
  String reject(String uuid) => '/service-requests/$uuid/reject';
  String updateStatus(String uuid) => '/service-requests/$uuid/status';
  String cancel(String uuid) => '/service-requests/$uuid/cancel';
  String images(String uuid) => '/service-requests/$uuid/images';
  String initiateChat(String uuid) => '/service-requests/$uuid/initiate-chat';
}

class TrackingEndpoints {
  const TrackingEndpoints();

  String update(String requestUuid) => '/tracking/$requestUuid/update';
  String latest(String requestUuid) => '/tracking/$requestUuid/latest';
  String history(String requestUuid) => '/tracking/$requestUuid/history';
}

class ConversationEndpoints {
  const ConversationEndpoints();

  String get list => '/conversations';
  String get create => '/conversations';
  String detail(String uuid) => '/conversations/$uuid';
  String markRead(String uuid) => '/conversations/$uuid/read';
  String delete(String uuid) => '/conversations/$uuid';
}

class MessageEndpoints {
  const MessageEndpoints();

  String send(String conversationUuid) =>
      '/conversations/$conversationUuid/messages';
}

class ReviewEndpoints {
  const ReviewEndpoints();

  String get create => '/reviews';
  String detail(String id) => '/reviews/$id';
}

class SkillShowcaseEndpoints {
  const SkillShowcaseEndpoints();

  String get list => '/skill-showcases';
  String get create => '/skill-showcases';
  String detail(String id) => '/skill-showcases/$id';
  String update(String id) => '/skill-showcases/$id';
  String delete(String id) => '/skill-showcases/$id';
}

class StoreEndpoints {
  const StoreEndpoints();

  String get list => '/stores';
  String get create => '/stores';
  String get myStores => '/stores/my-stores';
  String detail(String slug) => '/stores/$slug';
  String update(String id) => '/stores/$id';
  String delete(String id) => '/stores/$id';

  String products(String storeId) => '/stores/$storeId/products';
}

class ProductEndpoints {
  const ProductEndpoints();

  String detail(String slug) => '/products/$slug';
  String update(String id) => '/products/$id';
  String delete(String id) => '/products/$id';
}

class FavoriteEndpoints {
  const FavoriteEndpoints();

  String get list => '/favorites';
  String get add => '/favorites';
  String remove(String id) => '/favorites/$id';
}

class NotificationEndpoints {
  const NotificationEndpoints();

  String get list => '/notifications';
  String get readAll => '/notifications/read-all';
  String read(String id) => '/notifications/$id/read';
}

class ReportEndpoints {
  const ReportEndpoints();

  String get create => '/reports';
}

class BlockEndpoints {
  const BlockEndpoints();

  String get list => '/blocks';
  String get create => '/blocks';
  String unblock(String userId) => '/blocks/$userId';
}

class SupportTicketEndpoints {
  const SupportTicketEndpoints();

  String get list => '/support-tickets';
  String get create => '/support-tickets';
  String detail(String uuid) => '/support-tickets/$uuid';
  String reply(String uuid) => '/support-tickets/$uuid/replies';
}

class SearchEndpoints {
  const SearchEndpoints();

  String get global => '/search';
}
