import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/dashboard/screens/main_dashboard.dart';
import '../features/properties/screens/properties_screen.dart';
import '../features/properties/screens/my_listings_screen.dart';
import '../features/tenants/screens/tenants_screen.dart';
import '../features/listings/screens/listings_screen.dart';
import '../features/payments/screens/payments_screen.dart';
import '../features/forum/screens/forum_screen.dart';
import '../features/admin/screens/admin_screen.dart';
import '../features/subscriptions/screens/subscriptions_screen.dart';
import '../features/notifications/screens/notifications_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/profile/screens/saved_properties_screen.dart';
import '../features/profile/screens/privacy_security_screen.dart';
import '../features/profile/screens/payment_methods_screen.dart';
import '../features/properties/screens/property_details_screen.dart';
import '../features/properties/screens/add_listing_screen.dart';
import '../features/dashboard/screens/analytics_screen.dart';
import '../features/common/screens/generic_content_screen.dart';
import '../features/bookings/screens/booking_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../shared/widgets/main_scaffold.dart';

class AppRouter {
  AppRouter._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static const _publicRoutes = {
    '/onboarding',
    '/login',
    '/register',
    '/forgot-password',
  };

  /// Synchronous auth flag for the router redirect. Kept in sync by
  /// [UserProvider] on login/logout and seeded from `main()`.
  static bool isAuthenticated = false;

  /// Synchronous admin flag; gates the /admin route. Kept in sync by [UserProvider].
  static bool isAdmin = false;

  static GoRouter createRouter(bool hasCompletedOnboarding, bool isLoggedIn) {
    isAuthenticated = isLoggedIn;
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: isLoggedIn
          ? '/dashboard'
          : (hasCompletedOnboarding ? '/login' : '/onboarding'),
      redirect: (context, state) {
        final path = state.uri.path;
        final isPublic = _publicRoutes.contains(path);
        if (!isAuthenticated && !isPublic) return '/login';
        if (isAuthenticated && isPublic && path != '/onboarding') {
          return '/dashboard';
        }
        // Admin route requires an admin role.
        if (path == '/admin' && !isAdmin) return '/dashboard';
        return null;
      },
      routes: [
        GoRoute(
          path: '/onboarding',
          name: 'onboarding',
          builder: (context, state) => const OnboardingScreen(),
        ),
        // Immersive full-screen detail (outside the shell — has its own bar).
        GoRoute(
          path: '/property/:id',
          name: 'property-details',
          parentNavigatorKey: _rootNavigatorKey,
          builder: (context, state) =>
              PropertyDetailsScreen(propertyId: state.pathParameters['id'] ?? '1'),
        ),
        GoRoute(
          path: '/login',
          name: 'login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          name: 'register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/forgot-password',
          name: 'forgot-password',
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) {
            return MainScaffold(child: child);
          },
          routes: [
            GoRoute(
              path: '/dashboard',
              name: 'dashboard',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: MainDashboard(),
              ),
            ),
            GoRoute(
              path: '/my-listings',
              name: 'my-listings',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: MyListingsScreen(),
              ),
            ),
            GoRoute(
              path: '/properties',
              name: 'properties',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: PropertiesScreen(),
              ),
            ),
            GoRoute(
              path: '/tenants',
              name: 'tenants',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: TenantsScreen(),
              ),
            ),
            GoRoute(
              path: '/listings',
              name: 'listings',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ListingsScreen(),
              ),
            ),
            GoRoute(
              path: '/payments',
              name: 'payments',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: PaymentsScreen(),
              ),
            ),
            GoRoute(
              path: '/forum',
              name: 'forum',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ForumScreen(),
              ),
            ),
            GoRoute(
              path: '/admin',
              name: 'admin',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: AdminScreen(),
              ),
            ),
            GoRoute(
              path: '/subscriptions',
              name: 'subscriptions',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: SubscriptionsScreen(),
              ),
            ),
            GoRoute(
              path: '/profile',
              name: 'profile',
              pageBuilder: (context, state) => const NoTransitionPage(
                child: ProfileScreen(),
              ),
              routes: [
                GoRoute(
                  path: 'edit',
                  name: 'edit-profile',
                  builder: (context, state) => const EditProfileScreen(),
                ),
                GoRoute(
                  path: 'privacy',
                  name: 'privacy-security',
                  builder: (context, state) => const PrivacySecurityScreen(),
                ),
                GoRoute(
                  path: 'payments',
                  name: 'payment-methods',
                  builder: (context, state) => const PaymentMethodsScreen(),
                ),
                GoRoute(
                  path: 'saved',
                  name: 'saved-properties',
                  builder: (context, state) => const SavedPropertiesScreen(),
                ),
              ],
            ),
            GoRoute(
              path: '/notifications',
              name: 'notifications',
              builder: (context, state) => const NotificationsScreen(),
            ),
            GoRoute(
              path: '/add-listing',
              name: 'add-listing',
              builder: (context, state) => const AddListingScreen(),
            ),
            GoRoute(
              path: '/analytics',
              name: 'analytics',
              builder: (context, state) => const AnalyticsScreen(),
            ),
             GoRoute(
              path: '/generic/:title',
              name: 'generic',
              builder: (context, state) {
                 final title = state.pathParameters['title'] ?? 'Info';
                 return GenericContentScreen(title: title);
              },
            ),
            GoRoute(
              path: '/book-viewing',
              name: 'book-viewing',
              builder: (context, state) => const BookingScreen(),
            ),
          ],
        ),
      ],
    );
  }
}