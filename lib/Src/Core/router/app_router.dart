import 'package:go_router/go_router.dart';
import '../auth/auth_session.dart';
import '../../Features/auth/login_page.dart';
import '../../Features/dashboard/dashboard_page.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) {
    final atLogin = state.matchedLocation == '/login';
    if (!AuthSession.isAuthenticated && !atLogin) return '/login';
    if (AuthSession.isAuthenticated && atLogin) return '/dashboard';
    return null;
  },
  routes: [
    GoRoute(path: '/', redirect: (_, __) => '/dashboard'),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(
      path: '/:section',
      builder: (context, state) => DashboardPage(
        section: state.pathParameters['section'] ?? 'dashboard',
      ),
    ),
  ],
);
