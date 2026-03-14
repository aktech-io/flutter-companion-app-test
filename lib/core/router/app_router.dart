import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/calendar/presentation/screens/calendar_screen.dart';
import '../../features/bookings/presentation/screens/bookings_screen.dart';
import '../../features/bookings/presentation/screens/booking_confirm_screen.dart';
import '../../features/bookings/presentation/screens/booking_detail_screen.dart';
import '../../features/bookings/presentation/screens/booking_success_screen.dart';
import '../../features/payments/presentation/screens/payment_processing_screen.dart';
import '../../features/payments/presentation/screens/payment_history_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/notifications/presentation/screens/notification_inbox_screen.dart';
import '../../features/notifications/presentation/screens/notification_settings_screen.dart';
import '../../features/help/presentation/screens/help_faq_screen.dart';
import '../../features/credits/presentation/screens/credit_history_screen.dart';
import '../../features/players/presentation/screens/players_screen.dart';
import '../../features/coaches/presentation/screens/coach_list_screen.dart';
import '../../features/coaches/presentation/screens/coach_profile_screen.dart';
import '../../features/coaches/presentation/screens/coach_sessions_screen.dart';
import '../widgets/app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final isAuth = authState.isAuthenticated;
      final isLoading = authState.isLoading;
      final location = state.matchedLocation;

      // Always allow these routes
      if (location == '/splash' || location == '/onboarding') return null;
      if (isLoading) return null;

      // Unauthenticated: allow login/register, redirect others
      if (!isAuth) {
        if (location == '/login' || location == '/register') return null;
        return '/login';
      }

      // Authenticated: redirect away from auth screens
      if (location == '/login' || location == '/register') return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      // Main shell with bottom nav
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => ClientBottomNav(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            path: '/calendar',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CalendarScreen()),
          ),
          GoRoute(
            path: '/bookings',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: BookingsScreen()),
          ),
          GoRoute(
            path: '/account',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfileScreen()),
          ),
        ],
      ),
      // Full-screen routes (outside shell)
      GoRoute(
        path: '/booking/confirm',
        builder: (context, state) => const BookingConfirmScreen(),
      ),
      GoRoute(
        path: '/booking/processing',
        builder: (context, state) => const PaymentProcessingScreen(),
      ),
      GoRoute(
        path: '/booking/success',
        builder: (context, state) => const BookingSuccessScreen(),
      ),
      GoRoute(
        path: '/bookings/:id',
        builder: (context, state) => BookingDetailScreen(
          bookingId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/account/notifications',
        builder: (context, state) => const NotificationInboxScreen(),
      ),
      GoRoute(
        path: '/account/notification-settings',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: '/account/transactions',
        builder: (context, state) => const PaymentHistoryScreen(),
      ),
      GoRoute(
        path: '/account/credit-history',
        builder: (context, state) => const CreditHistoryScreen(),
      ),
      GoRoute(
        path: '/help',
        builder: (context, state) => const HelpFAQScreen(),
      ),
      GoRoute(
        path: '/account/players',
        builder: (context, state) => const PlayersScreen(),
      ),
      GoRoute(
        path: '/coaches',
        builder: (context, state) => const CoachListScreen(),
      ),
      GoRoute(
        path: '/coaches/:id',
        builder: (context, state) => CoachProfileScreen(
          coachId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/coach/sessions',
        builder: (context, state) => const CoachSessionsScreen(),
      ),
    ],
  );
});
