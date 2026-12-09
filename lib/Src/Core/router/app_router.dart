import 'package:go_router/go_router.dart';
import '../../Features/auth/login_page.dart';
import '../../Features/dashboard/dashboard_page.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/', redirect: (_, __) => '/login'),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(
      path: '/:section',
      builder: (context, state) => DashboardPage(
        section: state.pathParameters['section'] ?? 'dashboard',
      ),
    ),
  ],
);
