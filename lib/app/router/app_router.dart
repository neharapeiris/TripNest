import 'package:go_router/go_router.dart';

import '../../features/packing/packing_screen.dart';

import '../../core/widgets/main_navigation.dart';
import '../../features/dashboard/dashboard_screen.dart';
import '../../features/destinations/destinations_screen.dart';
import '../../features/trips/trips_screen.dart';
import '../../features/journal/journal_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/expenses/expenses_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainNavigation(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              name: 'home',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/explore',
              name: 'explore',
              builder: (context, state) => const DestinationsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/trips',
              name: 'trips',
              builder: (context, state) => const TripsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/journal',
              name: 'journal',
              builder: (context, state) => const JournalScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    // Expenses route
    GoRoute(
      path: '/expenses',
      name: 'expenses',
      builder: (context, state) => const ExpensesScreen(),
    ),
    GoRoute(
      path: '/packing',
      name: 'packing',
      builder: (context, state) => const PackingScreen(),
    ),
  ],
);
