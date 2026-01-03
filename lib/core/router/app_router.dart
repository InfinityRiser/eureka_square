import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/authentication/data/services/phone_auth_state.dart';
import '../../features/authentication/presentation/screens/forgot_password_screen.dart';
import '../../features/authentication/presentation/screens/login_screen.dart';
import '../../features/authentication/presentation/screens/phone_auth_screen.dart';
import '../../features/authentication/presentation/screens/register_screen.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/home/presentation/screens/profile_screen.dart';
import '../../features/home/presentation/screens/settings_screen.dart';
import '../../features/notifications/presentation/screens/notification_settings_screen.dart';

part 'app_router.g.dart';

/// Route names for type-safe navigation
abstract class AppRoutes {
  static const String splash = '/';
  static const String authLogin = '/auth/login';
  static const String authRegister = '/auth/register';
  static const String authForgotPassword = '/auth/forgot-password';
  static const String authPhone = '/auth/phone';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String favorites = '/favorites';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String notificationSettings = '/settings/notifications';
}

/// Router provider
@riverpod
GoRouter appRouter(Ref ref) {
  // Listen to Firebase auth changes directly
  final authStateChanges = FirebaseAuth.instance.authStateChanges();

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: _FirebaseAuthNotifier(authStateChanges),
    redirect: (context, state) {
      final user = FirebaseAuth.instance.currentUser;
      final isLoggingIn = state.matchedLocation.startsWith('/auth');
      final isSplash = state.matchedLocation == '/';
      final isFirebaseLink =
          state.matchedLocation == '/link' || state.matchedLocation.startsWith('/link?');

      debugPrint('🔍 Router redirect: ${state.matchedLocation}');
      debugPrint('🔍 Current user: ${user?.email ?? "null"}');

      // Skip redirect on splash
      if (isSplash) return null;

      // Handle Firebase link by redirecting to phone auth WITH state
      if (isFirebaseLink) {
        debugPrint('🔗 Firebase link detected, redirecting to phone auth with state');
        final globalState = PhoneAuthState.instance;
        debugPrint(
          '📦 Global state: otpSent=${globalState.otpSent}, phone=${globalState.phoneNumber}',
        );

        if (globalState.otpSent && globalState.phoneNumber != null) {
          // Build URL with query parameters
          final uri = Uri(
            path: '/auth/phone',
            queryParameters: {
              'phone': globalState.phoneNumber!,
              'vid': globalState.verificationId ?? '',
              'otp': 'true',
            },
          );
          debugPrint('🎯 Redirecting to: ${uri.toString()}');
          // Clear global state
          Future.delayed(const Duration(milliseconds: 100), () {
            PhoneAuthState.instance.clear();
          });
          return uri.toString();
        } else {
          debugPrint('⚠️  No global state, redirecting to phone auth without params');
          return AppRoutes.authPhone;
        }
      }

      // Not authenticated and not on auth page -> redirect to login
      if (user == null && !isLoggingIn) {
        debugPrint('❌ Not authenticated, redirecting to login');
        return AppRoutes.authLogin;
      }

      // Authenticated and on auth page -> redirect to home
      if (user != null && isLoggingIn) {
        debugPrint('✅ Authenticated, redirecting to home');
        return AppRoutes.home;
      }

      return null;
    },
    routes: [
      // Splash
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // Auth routes
      GoRoute(
        path: AppRoutes.authLogin,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.authRegister,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.authForgotPassword,
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.authPhone,
        name: 'phone-auth',
        builder: (context, state) {
          // Extract query parameters for state restoration
          final phoneNumber = state.uri.queryParameters['phone'];
          final verificationId = state.uri.queryParameters['vid'];
          final otpSent = state.uri.queryParameters['otp'] == 'true';

          return PhoneAuthScreen(
            initialPhone: phoneNumber,
            initialVerificationId: verificationId,
            initialOtpSent: otpSent,
          );
        },
      ),

      // Firebase reCAPTCHA redirect - handled by router redirect logic above
      GoRoute(path: '/link', name: 'link', builder: (context, state) => const SizedBox.shrink()),

      // Main app routes
      GoRoute(path: AppRoutes.home, name: 'home', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: AppRoutes.explore,
        name: 'explore',
        builder: (context, state) => const _PlaceholderScreen(title: 'Explore'),
      ),
      GoRoute(
        path: AppRoutes.favorites,
        name: 'favorites',
        builder: (context, state) => const _PlaceholderScreen(title: 'Favorites'),
      ),
      GoRoute(
        path: AppRoutes.profile,
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.notificationSettings,
        name: 'notification-settings',
        builder: (context, state) => const NotificationSettingsScreen(),
      ),
    ],
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
  );
}

/// Notifier for Firebase auth state changes
class _FirebaseAuthNotifier extends ChangeNotifier {
  _FirebaseAuthNotifier(Stream<User?> authStateChanges) {
    authStateChanges.listen((_) {
      notifyListeners();
    });
  }
}

/// Splash Screen with navigation to auth or home
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Give Firebase auth time to initialize
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    // Check Firebase auth state
    final currentUser = FirebaseAuth.instance.currentUser;

    debugPrint('🔍 Splash: Checking auth state...');
    debugPrint('🔍 Current user: ${currentUser?.email ?? "null"}');
    debugPrint('🔍 User ID: ${currentUser?.uid ?? "null"}');

    if (currentUser != null) {
      debugPrint('✅ User authenticated, navigating to home');
      if (!mounted) return;
      context.go(AppRoutes.home);
    } else {
      debugPrint('❌ No user found, navigating to login');
      if (!mounted) return;
      context.go(AppRoutes.authLogin);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [theme.colorScheme.primary, theme.colorScheme.primaryContainer],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Icon(Icons.auto_awesome, size: 64, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 32),
              Text(
                'Eureka Square',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Discover. Create. Inspire.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholder screen for unimplemented routes
class _PlaceholderScreen extends StatelessWidget {
  final String title;

  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 80,
              color: theme.colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Coming Soon',
              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// Error Screen
class ErrorScreen extends StatelessWidget {
  final Exception? error;

  const ErrorScreen({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 80, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 24),
            Text('Page Not Found', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.home),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Firebase Link Handler V2 - Uses query parameters for state preservation
/// This handles the /link redirect that Firebase Phone Auth uses
class _FirebaseLinkHandlerV2 extends StatefulWidget {
  const _FirebaseLinkHandlerV2();

  @override
  State<_FirebaseLinkHandlerV2> createState() => _FirebaseLinkHandlerV2State();
}

class _FirebaseLinkHandlerV2State extends State<_FirebaseLinkHandlerV2> {
  @override
  void initState() {
    super.initState();
    // Navigate back to phone auth WITH state in query parameters
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final globalState = PhoneAuthState.instance;

        if (globalState.otpSent && globalState.phoneNumber != null) {
          debugPrint('🔗 Navigating to phone auth WITH state parameters');
          // Build URL with query parameters for state restoration
          final uri = Uri(
            path: '/auth/phone',
            queryParameters: {
              'phone': globalState.phoneNumber!,
              'vid': globalState.verificationId ?? '',
              'otp': 'true',
            },
          );

          context.go(uri.toString());

          // Clear global state after navigation
          Future.delayed(const Duration(milliseconds: 100), () {
            PhoneAuthState.instance.clear();
          });
        } else {
          debugPrint('🔗 No state to restore, going to phone auth');
          context.go(AppRoutes.authPhone);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 24),
            Text('Processing authentication...'),
          ],
        ),
      ),
    );
  }
}
