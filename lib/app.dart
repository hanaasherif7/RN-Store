import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:store/auth/login_screen.dart';
import 'package:store/core/notification_service.dart';
import 'package:store/core/settings_controller.dart';
import 'package:store/features/customer/layout.dart';
import 'package:store/onboarding/onboarding_screen.dart';
import 'package:store/themes/app_theme.dart';
import 'package:store/themes/colors.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Store extends StatelessWidget {
  const Store({super.key});

  Future<Widget> _getInitialScreen() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;

    if (!hasSeenOnboarding) {
      return const OnboardingScreen();
    }

    final supabase = Supabase.instance.client;
    final session = supabase.auth.currentSession;

    if (session == null) {
      return const LoginScreen();
    }

    try {
      final profile = await supabase
          .from('profiles')
          .select('role, is_banned')
          .eq('id', session.user.id)
          .maybeSingle();

      if (profile?['is_banned'] == true) {
        await supabase.auth.signOut();
        return const LoginScreen();
      }

      await NotificationService.initAndSaveToken();

      final isAdmin = (profile?['role'] == 'admin');
      return Layout(isAdmin: isAdmin);
    } catch (_) {
      return const Layout(isAdmin: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsController.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'RN Store',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: settings.themeMode,
          locale: settings.locale,
          home: FutureBuilder<Widget>(
            future: _getInitialScreen(),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return Scaffold(
                  body: Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),
                );
              }
              return snapshot.data ?? const LoginScreen();
            },
          ),
        );
      },
    );
  }
}