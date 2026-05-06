import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/event_setup/presentation/event_setup_screen.dart';
import '../../features/check_in/presentation/check_in_screen.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/logs/presentation/logs_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/setup',
  routes: [
    GoRoute(
      path: '/setup',
      builder: (context, state) => const EventSetupScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/check-in',
      builder: (context, state) => const CheckInScreen(),
    ),
    GoRoute(
      path: '/logs',
      builder: (context, state) => const LogsScreen(),
    ),
  ],
);
