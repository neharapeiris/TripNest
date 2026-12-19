import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _currentUserInitial() {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final displayName = user?.displayName?.trim();
      final emailName = user?.email?.split('@').first.trim();
      final username = displayName?.isNotEmpty == true
          ? displayName!
          : emailName?.isNotEmpty == true
          ? emailName!
          : 'Traveller';
      return username[0].toUpperCase();
    } catch (_) {
      return 'T';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final usernameInitial = _currentUserInitial();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Dashboard header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.explore_rounded,
                      color: AppColors.primary,
                      size: 27,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'TripNest',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none_rounded),
                    tooltip: 'Notifications',
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Open profile',
                    onPressed: () => context.goNamed('profile'),
                    icon: CircleAvatar(
                      radius: 21,
                      backgroundColor: AppColors.primary.withValues(
                        alpha: 0.15,
                      ),
                      child: Text(
                        usernameInitial,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // Greeting
              Text(
                'Good day, Traveller! 👋',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: AppColors.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'YOUR NEXT ADVENTURE STARTS HERE',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.primary,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Explore more.\nWorry less.',
                style: AppTextStyles.heading.copyWith(
                  color: theme.colorScheme.onSurface,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                'Plan your journeys, organise your trips, '
                'and keep every important detail in one place.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.muted,
                  height: 1.6,
                ),
              ),

              const SizedBox(height: 28),

              // Plan a trip card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.luggage_rounded,
                      color: Colors.white,
                      size: 34,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Ready for your next trip?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Start organising your next adventure '
                      'with TripNest.',
                      style: TextStyle(color: Colors.white, height: 1.5),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: () => context.goNamed('trips'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.darkBackground,
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Plan a trip'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Upcoming trips heading
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Upcoming trips',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.goNamed('trips'),
                    child: const Text('See all'),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Upcoming trips horizontal carousel
              SizedBox(
                height: 215,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    _UpcomingTripCard(
                      destination: 'Bali',
                      country: 'Indonesia',
                      dates: '12 – 18 January 2027',
                      status: 'Upcoming',
                      icon: Icons.beach_access_rounded,
                      gradient: [Color(0xFF168B83), Color(0xFF55C6A5)],
                    ),
                    SizedBox(width: 14),
                    _UpcomingTripCard(
                      destination: 'Tokyo',
                      country: 'Japan',
                      dates: '05 – 12 February 2027',
                      status: 'Upcoming',
                      icon: Icons.location_city_rounded,
                      gradient: [Color(0xFF5266A8), Color(0xFF899BD5)],
                    ),
                    SizedBox(width: 14),
                    _UpcomingTripCard(
                      destination: 'Paris',
                      country: 'France',
                      dates: '20 – 27 March 2027',
                      status: 'Upcoming',
                      icon: Icons.apartment_rounded,
                      gradient: [Color(0xFFB47756), Color(0xFFE6B68C)],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Travel workspace heading
              Text(
                'Your travel workspace',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.map_outlined,
                      title: 'Destinations',
                      subtitle: 'Discover places',
                      onTap: () => context.goNamed('explore'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.calendar_month_outlined,
                      title: 'My Trips',
                      subtitle: 'Organise journeys',
                      onTap: () => context.goNamed('trips'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'My Budget',
                      subtitle: 'Track expenses',
                      onTap: () => context.goNamed('expenses'),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.checklist_rounded,
                      title: 'Packing',
                      subtitle: 'Prepare essentials',
                      onTap: () => context.goNamed('packing'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// Upcoming trip card
class _UpcomingTripCard extends StatelessWidget {
  final String destination;
  final String country;
  final String dates;
  final String status;
  final IconData icon;
  final List<Color> gradient;

  const _UpcomingTripCard({
    required this.destination,
    required this.country,
    required this.dates,
    required this.status,
    required this.icon,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 255,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Icon(
                Icons.flight_takeoff_rounded,
                color: Colors.white,
                size: 26,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Icon(icon, color: Colors.white.withValues(alpha: 0.85), size: 30),
          const SizedBox(height: 8),
          Text(
            destination,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            country,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                color: Colors.white,
                size: 13,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  dates,
                  style: const TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Quick action card
class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.primary, size: 28),
              const SizedBox(height: 18),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
