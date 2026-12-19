import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app.dart';
import '../../core/services/firebase_sync_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_mode_provider.dart';
import 'auth_screen.dart';

class AuthGate extends ConsumerStatefulWidget {
  const AuthGate({super.key});

  @override
  ConsumerState<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends ConsumerState<AuthGate> {
  StreamSubscription<User?>? _subscription;
  Timer? _syncTimer;
  User? _user;
  bool _loading = true;
  String? _error;
  int _authEvent = 0;

  @override
  void initState() {
    super.initState();
    _subscription = FirebaseAuth.instance.authStateChanges().listen(
      _handleUser,
      onError: (Object error) {
        if (mounted) {
          setState(() {
            _error = error.toString();
            _loading = false;
          });
        }
      },
    );
  }

  Future<void> _handleUser(User? user) async {
    final event = ++_authEvent;
    _syncTimer?.cancel();

    if (user == null) {
      StorageService.syncPending = null;
      await StorageService.setUserId(null);
      if (!mounted || event != _authEvent) return;
      setState(() {
        _user = null;
        _loading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });
    await StorageService.setUserId(user.uid);
    StorageService.syncPending = () =>
        FirebaseSyncService.syncPending(user.uid);
    await FirebaseSyncService.syncAndPull(user.uid);
    if (!mounted || event != _authEvent) return;

    _user = user;
    _loading = false;
    _syncTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      FirebaseSyncService.syncPending(user.uid);
    });
    setState(() {});
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    if (_loading) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeMode,
        home: const Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }
    if (_error != null) {
      return MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(body: Center(child: Text('Firebase error: $_error'))),
      );
    }
    return _user == null
        ? AuthScreen(themeMode: themeMode)
        : const TripNestApp();
  }
}
