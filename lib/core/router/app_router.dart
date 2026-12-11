import 'package:go_router/go_router.dart';
import 'package:notice_101/features/notices/presentation/notices_screen.dart';

abstract final class AppRoutes {
  static const notices = '/';
}

abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.notices,
    routes: [
      GoRoute(
        path: AppRoutes.notices,
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
  );
}
