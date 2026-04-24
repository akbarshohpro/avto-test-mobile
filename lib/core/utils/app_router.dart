import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:avtotest/features/auth/presentation/providers/auth_providers.dart';
import 'package:avtotest/features/auth/presentation/pages/login_page.dart';
import 'package:avtotest/features/auth/presentation/pages/register_page.dart';
import 'package:avtotest/features/home/presentation/pages/home_page.dart';
import 'package:avtotest/features/auth/presentation/pages/language_page.dart';
import 'package:avtotest/features/auth/presentation/pages/reset_password_page.dart';
import 'package:avtotest/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:avtotest/features/pro/presentation/pages/pro_page.dart';
import 'package:avtotest/features/admin/presentation/pages/admin_home_page.dart';
import 'package:avtotest/core/providers/flavor_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  final appFlavor = ref.watch(appFlavorProvider);
  
  return GoRouter(
    initialLocation: appFlavor == AppFlavor.admin ? '/' : '/language',
    refreshListenable: _RouterRefreshStream(ref),
    redirect: (context, state) {
      // Bypass all auth checks for Admin app
      if (appFlavor == AppFlavor.admin) return null;

      final authState = ref.read(authProvider);
      if (authState.isLoading) return null; // Wait for the process to finish
      
      final isLoggedIn = authState.user != null;
      final isLanguageSelected = prefs.getBool('is_language_selected') ?? false;
      final location = state.matchedLocation;

      if (!isLoggedIn) {
        if (!isLanguageSelected) {
          return location == '/language' ? null : '/language';
        } else {
          if (location == '/language') return '/login';
          if (location == '/reset-password') return null;
          if (location == '/verify-otp') return null; 
          return (location == '/login' || location == '/register') ? null : '/login';
        }
      }

      if (isLoggedIn && (location == '/login' || location == '/register' || location == '/language')) {
        return '/';
      }
      
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => appFlavor == AppFlavor.admin 
            ? const AdminHomePage() 
            : const HomePage(),
      ),
      GoRoute(
        path: '/language',
        builder: (context, state) => const LanguagePage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/pro',
        builder: (context, state) => const ProPage(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (context, state) => const ResetPasswordPage(),
      ),
      GoRoute(
        path: '/verify-otp',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final email = extra?['email'] as String? ?? '';
          final isRecovery = extra?['isRecovery'] as bool? ?? false;
          return VerifyOtpPage(email: email, isRecovery: isRecovery);
        },
      ),
    ],
  );
});

class _RouterRefreshStream extends ChangeNotifier {
  _RouterRefreshStream(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}
