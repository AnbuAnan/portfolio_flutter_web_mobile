import 'package:go_router/go_router.dart';

import '../features/view/home_view.dart';

/// App router configuration
/// You can use this with GoRouter if you want navigation
final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (_, __) => const HomeView(),
    ),
  ],
);
