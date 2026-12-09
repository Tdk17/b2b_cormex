import 'package:go_router/go_router.dart';
import '../auth/auth_session.dart';
import '../../Features/auth/login_page.dart';
import '../../Features/auth/signup_page.dart';
import '../../Features/dashboard/dashboard_page.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  redirect: (context, state) {
    final isPublic = state.matchedLocation == '/login' || state.matchedLocation == '/signup';
    if (!AuthSession.isAuthenticated && !isPublic) return '/login';
    if (AuthSession.isAuthenticated && isPublic) return '/dashboard';
    return null;
  },
  routes: [
    GoRoute(path: '/', redirect: (_, __) => '/dashboard'),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(path: '/signup', builder: (context, state) => const SignupPage()),
    GoRoute(
      path: '/:section',
      builder: (context, state) => DashboardPage(
        section: state.pathParameters['section'] ?? 'dashboard',
      ),
    ),
  ],
);
