import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/theme/theme_mode_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late String name =
      FirebaseAuth.instance.currentUser?.displayName ?? 'Traveller';
  late String email = FirebaseAuth.instance.currentUser?.email ?? '';
  String location = 'Sri Lanka';
  String travelStyle = 'Adventure';
  String preferredCurrency = 'LKR';

  bool notificationsEnabled = true;
  bool remindersEnabled = true;

  Future<void> _editProfile() async {
    final nameController = TextEditingController(text: name);
    final emailController = TextEditingController(text: email);
    final locationController = TextEditingController(text: location);

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty ||
                  emailController.text.trim().isEmpty) {
                return;
              }

              setState(() {
                name = nameController.text.trim();
                email = emailController.text.trim();
                location = locationController.text.trim();
              });

              Navigator.pop(dialogContext);
            },
            child: const Text('Save changes'),
          ),
        ],
      ),
    );

    nameController.dispose();
    emailController.dispose();
    locationController.dispose();
  }

  Future<void> _selectTravelStyle() async {
    final styles = [
      'Adventure',
      'Relaxation',
      'Cultural',
      'Nature',
      'Luxury',
      'Budget',
    ];

    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Preferred travel style', style: AppTextStyles.title),
          const SizedBox(height: 12),
          ...styles.map(
            (style) => ListTile(
              leading: const Icon(
                Icons.travel_explore,
                color: AppColors.primary,
              ),
              title: Text(style),
              trailing: travelStyle == style
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.pop(context, style),
            ),
          ),
        ],
      ),
    );

    if (selected != null) {
      setState(() => travelStyle = selected);
    }
  }

  Future<void> _selectCurrency() async {
    final currencies = ['LKR', 'USD', 'EUR', 'GBP', 'INR', 'AUD'];

    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Preferred currency', style: AppTextStyles.title),
          const SizedBox(height: 12),
          ...currencies.map(
            (currency) => ListTile(
              title: Text(currency),
              trailing: preferredCurrency == currency
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () => Navigator.pop(context, currency),
            ),
          ),
        ],
      ),
    );

    if (selected != null) {
      setState(() => preferredCurrency = selected);
    }
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'TripNest',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.flight_takeoff,
        color: AppColors.primary,
        size: 40,
      ),
      applicationLegalese: '© 2026 TripNest. All rights reserved.',
      children: const [
        SizedBox(height: 12),
        Text(
          'TripNest helps independent travellers discover destinations, '
          'plan trips, manage expenses, organise packing lists and '
          'save unforgettable travel memories.',
        ),
      ],
    );
  }

  Future<void> _showLogoutConfirmation() async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your saved trip data will remain in your account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (shouldSignOut == true) await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 25, 20, 30),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'YOUR ACCOUNT',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text('My Profile', style: AppTextStyles.heading),
                    const SizedBox(height: 22),

                    // Profile header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? AppColors.darkSurface
                            : AppColors.darkBackground,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 43,
                            backgroundColor: AppColors.primary.withValues(
                              alpha: 0.2,
                            ),
                            child: Text(
                              name.isNotEmpty ? name[0].toUpperCase() : 'T',
                              style: const TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 13),
                          Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            email,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 15),
                          OutlinedButton.icon(
                            onPressed: _editProfile,
                            icon: const Icon(Icons.edit_outlined, size: 17),
                            label: const Text('Edit profile'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white38),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 26),
                    const Text(
                      'Travel preferences',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 12),

                    _profileTile(
                      icon: Icons.explore_outlined,
                      title: 'Travel style',
                      subtitle: travelStyle,
                      onTap: _selectTravelStyle,
                    ),
                    _profileTile(
                      icon: Icons.currency_exchange,
                      title: 'Preferred currency',
                      subtitle: preferredCurrency,
                      onTap: _selectCurrency,
                    ),
                    _profileTile(
                      icon: Icons.location_on_outlined,
                      title: 'Home location',
                      subtitle: location,
                      onTap: _editProfile,
                    ),

                    const SizedBox(height: 25),
                    const Text(
                      'Notifications & settings',
                      style: AppTextStyles.title,
                    ),
                    const SizedBox(height: 12),

                    _switchTile(
                      icon: Icons.notifications_outlined,
                      title: 'Notifications',
                      subtitle: 'Receive travel updates and alerts',
                      value: notificationsEnabled,
                      onChanged: (value) {
                        setState(() => notificationsEnabled = value);
                      },
                    ),
                    _switchTile(
                      icon: Icons.alarm_outlined,
                      title: 'Trip reminders',
                      subtitle: 'Get reminders about upcoming trips',
                      value: remindersEnabled,
                      onChanged: (value) {
                        setState(() => remindersEnabled = value);
                      },
                    ),
                    _switchTile(
                      icon: Icons.dark_mode_outlined,
                      title: 'Dark mode',
                      subtitle: 'Use a darker appearance',
                      value: themeMode == ThemeMode.dark,
                      onChanged: (value) {
                        ref
                            .read(themeModeProvider.notifier)
                            .setThemeMode(
                              value ? ThemeMode.dark : ThemeMode.light,
                            );
                      },
                    ),

                    const SizedBox(height: 25),
                    const Text('About TripNest', style: AppTextStyles.title),
                    const SizedBox(height: 12),

                    _profileTile(
                      icon: Icons.info_outline,
                      title: 'About the application',
                      subtitle: 'Version 1.0.0',
                      onTap: _showAbout,
                    ),
                    _profileTile(
                      icon: Icons.help_outline,
                      title: 'Help & support',
                      subtitle: 'Get assistance with TripNest',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Help and support will be available soon.',
                            ),
                          ),
                        );
                      },
                    ),
                    _profileTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy information',
                      subtitle: 'Your data and privacy',
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Privacy information'),
                            content: const Text(
                              'This prototype stores profile information '
                              'locally in the current app session. '
                              'Cloud synchronisation and account services '
                              'are not configured yet.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _showLogoutConfirmation,
                        icon: const Icon(Icons.logout),
                        label: const Text('Sign out'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Center(
                      child: Text(
                        'Made for travellers, by travellers ✈️',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.primary),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: SwitchListTile(
        secondary: Icon(icon, color: AppColors.primary),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        value: value,
        activeThumbColor: AppColors.primary,
        onChanged: onChanged,
      ),
    );
  }
}
