import 'package:go_router/go_router.dart';
import '../../Features/dashboard/dashboard_page.dart';

final appRouter = GoRouter(
  initialLocation: '/dashboard',
  routes: [
    GoRoute(path: '/', redirect: (_, __) => '/dashboard'),
    GoRoute(
      path: '/:section',
      builder: (context, state) => DashboardPage(
        section: state.pathParameters['section'] ?? 'dashboard',
      ),
    ),
  ],
);
