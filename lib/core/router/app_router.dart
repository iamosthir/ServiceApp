import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/auth_state.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/onboarding_screen.dart';
import '../../features/auth/screens/otp_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/reset_password_screen.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/categories/screens/categories_screen.dart';
import '../../features/categories/screens/professional_detail_screen.dart';
import '../../features/categories/screens/professionals_list_screen.dart';
import '../../features/categories/screens/subcategory_list_screen.dart';
import '../../features/chat/screens/chat_info_screen.dart';
import '../../features/chat/screens/chat_room_screen.dart';
import '../../features/chat/screens/conversation_list_screen.dart';
import '../../features/favorites/screens/favorites_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/marketplace/screens/add_product_screen.dart';
import '../../features/marketplace/screens/create_store_screen.dart';
import '../../features/marketplace/data/models/store_model.dart';
import '../../features/marketplace/screens/my_stores_screen.dart';
import '../../features/marketplace/screens/product_detail_screen.dart';
import '../../features/marketplace/screens/store_detail_screen.dart';
import '../../features/marketplace/screens/stores_list_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/professional_dashboard/screens/pro_active_order_screen.dart';
import '../../features/professional_dashboard/screens/pro_earnings_screen.dart';
import '../../features/professional_dashboard/screens/pro_order_history_screen.dart';
import '../../features/professional_dashboard/screens/pro_profile_screen.dart';
import '../../features/professional_dashboard/screens/professional_dashboard_screen.dart';
import '../../features/professional_dashboard/screens/professional_registration_screen.dart';
import '../../features/reports/data/report_target.dart';
import '../../features/reports/screens/submit_report_screen.dart';
import '../../features/reviews/screens/review_screen.dart';
import '../../features/service_requests/screens/my_orders_screen.dart';
import '../../features/service_requests/screens/order_detail_screen.dart';
import '../../features/service_requests/screens/request_service_screen.dart';
import '../../features/skill_showcase/data/models/skill_showcase_model.dart';
import '../../features/skill_showcase/screens/create_skill_showcase_screen.dart';
import '../../features/skill_showcase/screens/my_skill_showcases_screen.dart';
import '../../features/skill_showcase/screens/skill_showcase_detail_screen.dart';
import '../../features/skill_showcase/screens/skill_showcase_screen.dart';
import '../../features/tracking/screens/order_tracking_screen.dart';
import '../../features/settings/screens/about_screen.dart';
import '../../features/settings/screens/blocked_users_screen.dart';
import '../../features/settings/screens/change_password_screen.dart';
import '../../features/settings/screens/create_ticket_screen.dart';
import '../../features/search/screens/search_screen.dart';
import '../../features/settings/screens/profile_detail_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/settings/screens/support_screen.dart';
import '../../features/settings/screens/ticket_detail_screen.dart';
import '../../features/shell/main_shell.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/animated_branch_container.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String register = '/register';
  static const String otp = '/otp';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  static const String home = '/home';
  static const String categories = '/categories';
  static const String chat = '/chat';
  static const String marketplace = '/marketplace';
  static const String settings = '/settings';

  static const String myStores = '/my-stores';
  static const String marketplaceCreateStore = '/marketplace/create-store';
  static const String marketplaceEditStore = '/marketplace/edit-store';
  static const String marketplaceStoreDetail = '/marketplace/store/:slug';
  static const String marketplaceProductDetail = '/marketplace/product/:slug';
  static const String marketplaceAddProduct =
      '/marketplace/store/:slug/add-product';

  static String marketplaceStoreDetailFor(String slug) =>
      '/marketplace/store/$slug';
  static String marketplaceProductDetailFor(String slug) =>
      '/marketplace/product/$slug';
  static String marketplaceAddProductFor(String storeSlug) =>
      '/marketplace/store/$storeSlug/add-product';

  static const String professionals = '/professionals';
  static const String favorites = '/favorites';
  static const String notifications = '/notifications';
  static const String serviceRequests = '/service-requests';
  static const String tracking = '/tracking';
  static const String reviews = '/reviews';
  static const String professionalDashboard = '/professional-dashboard';

  static const String changePassword = '/settings/change-password';
  static const String myOrders = '/my-orders';
  static const String orderDetail = '/orders/:orderUuid';
  static String orderDetailFor(String uuid) => '/orders/$uuid';
  static const String support = '/support';
  static const String createTicket = '/support/new';
  static const String ticketDetail = '/support/:ticketId';
  static const String blockedUsers = '/settings/blocked-users';
  static const String about = '/settings/about';
  static const String profileDetail = '/settings/profile';

  static String ticketDetailFor(String ticketId) => '/support/$ticketId';

  static const String requestService = '/request-service/:professionalId';
  static String requestServiceFor(String professionalId) =>
      '/request-service/$professionalId';

  static const String orderTracking = '/tracking/:orderId';
  static String orderTrackingFor(String orderId) => '/tracking/$orderId';
  static const String review = '/review/:orderId';
  static String reviewFor(String orderId) => '/review/$orderId';
  static const String professionalRegistration = '/pro/register';
  static const String professionalDashboardHome = '/pro/dashboard';
  static const String proActiveOrder = '/pro/active-order';
  static const String proOrderHistory = '/pro/history';
  static const String proEarnings = '/pro/earnings';
  static const String proProfile = '/pro/profile';

  static const String search = '/search';

  static const String skillShowcase = '/skills';
  static const String skillShowcaseDetail = '/skills/:skillId';
  static const String createSkillShowcase = '/skills/new';
  static const String editSkillShowcase = '/skills/edit';
  static const String mySkillShowcases = '/my-skills';
  static String skillShowcaseDetailFor(String skillId) => '/skills/$skillId';

  // Categories drilldown — paths use placeholders, helpers fill them in.
  static const String categoryDetail = '/category/:categorySlug';
  static const String subcategoryDetail =
      '/category/:categorySlug/subcategory/:subSlug';
  static const String categoryProfessionals =
      '/category/:categorySlug/professionals';
  static const String professionalDetail = '/professional/:id';
  static const String chatRoom = '/conversation/:conversationId';
  static const String chatInfo = '/conversation/:conversationId/info';
  static String chatInfoFor(String conversationId) =>
      '/conversation/$conversationId/info';

  /// Generic "Report X" surface. The concrete target is passed through
  /// [GoRouterState.extra] as a [ReportTarget], so the same route handles
  /// reports for users, reviews, products, and stores without encoding
  /// the target type in the URL.
  static const String submitReport = '/report';

  static String categoryDetailFor(String slug) => '/category/$slug';
  static String subcategoryDetailFor(String catSlug, String subSlug) =>
      '/category/$catSlug/subcategory/$subSlug';
  static String categoryProfessionalsFor(String catSlug) =>
      '/category/$catSlug/professionals';
  static String professionalDetailFor(String id) => '/professional/$id';
  static String chatRoomFor(String conversationId) =>
      '/conversation/$conversationId';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorHomeKey = GlobalKey<NavigatorState>();
final _shellNavigatorCategoriesKey = GlobalKey<NavigatorState>();
final _shellNavigatorChatKey = GlobalKey<NavigatorState>();
final _shellNavigatorMarketplaceKey = GlobalKey<NavigatorState>();
final _shellNavigatorSettingsKey = GlobalKey<NavigatorState>();

/// Adapts a Riverpod [StateNotifier] into a [Listenable] that GoRouter's
/// [refreshListenable] understands. When [AuthState] changes, GoRouter
/// re-evaluates its `redirect` callback.
class _AuthNotifierListenable extends ChangeNotifier {
  _AuthNotifierListenable(Ref ref) {
    ref.listen<AuthState>(authStateProvider, (_, _) {
      notifyListeners();
    });
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final authListenable = _AuthNotifierListenable(ref);

  /// Routes that don't require authentication.
  const publicRoutes = {
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.login,
    AppRoutes.register,
    AppRoutes.otp,
    AppRoutes.forgotPassword,
    AppRoutes.resetPassword,
  };

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    refreshListenable: authListenable,
    redirect: (context, state) {
      final auth = ref.read(authStateProvider);

      // Don't redirect until hydration is complete — the splash screen
      // handles the initial route decision.
      if (!auth.hydrated) return null;

      final currentPath = state.uri.path;
      final isOnPublicRoute = publicRoutes.contains(currentPath);

      // Token was cleared (401 or explicit logout) while on a protected
      // route → kick back to login.
      if (!auth.isAuthenticated && !isOnPublicRoute) {
        return AppRoutes.login;
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const SplashScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const LoginScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const RegisterScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.otp,
        pageBuilder: (context, state) {
          final phone = state.uri.queryParameters['phone'];
          final purpose =
              OtpPurpose.tryParse(state.uri.queryParameters['purpose']) ??
                  OtpPurpose.registration;
          return _slidePage(
            context,
            state,
            OtpScreen(
              phoneNumber: phone ?? '+964 770 123 4567',
              purpose: purpose,
            ),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ForgotPasswordScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ResetPasswordScreen(),
        ),
      ),
      StatefulShellRoute(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        navigatorContainerBuilder: (context, navigationShell, children) =>
            AnimatedBranchContainer(
          currentIndex: navigationShell.currentIndex,
          children: children,
        ),
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHomeKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder: (context, state) =>
                    _noTransitionPage(state, const HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorCategoriesKey,
            routes: [
              GoRoute(
                path: AppRoutes.categories,
                pageBuilder: (context, state) =>
                    _noTransitionPage(state, const CategoriesScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorChatKey,
            routes: [
              GoRoute(
                path: AppRoutes.chat,
                pageBuilder: (context, state) =>
                    _noTransitionPage(state, const ConversationListScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorMarketplaceKey,
            routes: [
              GoRoute(
                path: AppRoutes.marketplace,
                pageBuilder: (context, state) =>
                    _noTransitionPage(state, const StoresListScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorSettingsKey,
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                pageBuilder: (context, state) =>
                    _noTransitionPage(state, const SettingsScreen()),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.search,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const SearchScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.professionals,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ProfessionalsListScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.categoryProfessionals,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          ProfessionalsListScreen(
            categorySlug: state.pathParameters['categorySlug'],
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.categoryDetail,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          SubcategoryListScreen(
            categorySlug: state.pathParameters['categorySlug']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.subcategoryDetail,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          ProfessionalsListScreen(
            categorySlug: state.pathParameters['categorySlug']!,
            subcategorySlug: state.pathParameters['subSlug']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.professionalDetail,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          ProfessionalDetailScreen(
            professionalId: state.pathParameters['id']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.requestService,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          RequestServiceScreen(
            professionalId: state.pathParameters['professionalId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.chatRoom,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          ChatRoomScreen(
            conversationId: state.pathParameters['conversationId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.chatInfo,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          ChatInfoScreen(
            conversationId: state.pathParameters['conversationId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.submitReport,
        pageBuilder: (context, state) {
          final target = state.extra as ReportTarget;
          return _slidePage(
            context,
            state,
            SubmitReportScreen(target: target),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.favorites,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const FavoritesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.myStores,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const MyStoresScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.marketplaceCreateStore,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const CreateStoreScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.marketplaceEditStore,
        pageBuilder: (context, state) {
          final store = state.extra as StoreModel?;
          return _slidePage(
            context,
            state,
            CreateStoreScreen(editStore: store),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.marketplaceStoreDetail,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          StoreDetailScreen(slug: state.pathParameters['slug']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.marketplaceProductDetail,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          ProductDetailScreen(slug: state.pathParameters['slug']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.marketplaceAddProduct,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          AddProductScreen(storeSlug: state.pathParameters['slug']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ChangePasswordScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.myOrders,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const MyOrdersScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.orderDetail,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          OrderDetailScreen(
            orderUuid: state.pathParameters['orderUuid']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.support,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const SupportScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.createTicket,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const CreateTicketScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.ticketDetail,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          TicketDetailScreen(
            ticketId: state.pathParameters['ticketId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.blockedUsers,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const BlockedUsersScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.about,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const AboutScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.profileDetail,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ProfileDetailScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const NotificationsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.serviceRequests,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const _StubScreen(
            title: 'Service requests',
            route: AppRoutes.serviceRequests,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.orderTracking,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          OrderTrackingScreen(
            orderId: state.pathParameters['orderId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.review,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          ReviewScreen(orderId: state.pathParameters['orderId']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.professionalRegistration,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ProfessionalRegistrationScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.professionalDashboardHome,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ProfessionalDashboardScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.proActiveOrder,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ProActiveOrderScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.proOrderHistory,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ProOrderHistoryScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.proEarnings,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ProEarningsScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.proProfile,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ProProfileScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.skillShowcase,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const SkillShowcaseScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.createSkillShowcase,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const CreateSkillShowcaseScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.editSkillShowcase,
        pageBuilder: (context, state) {
          final showcase = state.extra as SkillShowcaseModel?;
          return _slidePage(
            context,
            state,
            CreateSkillShowcaseScreen(editShowcase: showcase),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.mySkillShowcases,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const MySkillShowcasesScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.skillShowcaseDetail,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          SkillShowcaseDetailScreen(
            skillId: state.pathParameters['skillId']!,
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.tracking,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const _StubScreen(title: 'Tracking', route: AppRoutes.tracking),
        ),
      ),
      GoRoute(
        path: AppRoutes.reviews,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const _StubScreen(title: 'Reviews', route: AppRoutes.reviews),
        ),
      ),
      GoRoute(
        path: AppRoutes.professionalDashboard,
        pageBuilder: (context, state) => _slidePage(
          context,
          state,
          const ProfessionalDashboardScreen(),
        ),
      ),
    ],
    errorPageBuilder: (context, state) => _slidePage(
      context,
      state,
      _StubScreen(
        title: 'Not found',
        route: state.uri.toString(),
      ),
    ),
  );
});

// RTL-aware slide + fade page transition.
Page<T> _slidePage<T>(
  BuildContext context,
  GoRouterState state,
  Widget child,
) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 300),
    reverseTransitionDuration: const Duration(milliseconds: 250),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final isRtl = Directionality.of(context) == TextDirection.rtl;
      final slideBegin = Offset(isRtl ? -1.0 : 1.0, 0);
      return SlideTransition(
        position: Tween<Offset>(
          begin: slideBegin,
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeOut,
          ),
          child: child,
        ),
      );
    },
  );
}

// Shell branches preserve navigation state in an IndexedStack. Use a
// no-transition page so tab switches don't slide — entrance animations
// inside each tab screen handle the visual reveal instead.
Page<T> _noTransitionPage<T>(GoRouterState state, Widget child) {
  return NoTransitionPage<T>(key: state.pageKey, child: child);
}

// Placeholder screen used until every real screen lands in later phases.
class _StubScreen extends StatelessWidget {
  final String title;
  final String route;

  const _StubScreen({required this.title, required this.route});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.xl,
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: theme.textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  route,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textTertiary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Stubbed screen — to be implemented in later phases.',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
