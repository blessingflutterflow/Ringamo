import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'theme/app_theme.dart';

// Import screens
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/dialer_screen.dart';
import 'screens/active_call_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const RingaMoApp());
}

class RingaMoApp extends StatelessWidget {
  const RingaMoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'RingaMo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}

// Router configuration
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/auth',
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: '/dialer',
      builder: (context, state) => const DialerScreen(),
    ),
    GoRoute(
      path: '/active-call',
      builder: (context, state) {
        final phoneNumber = state.uri.queryParameters['phone'] ?? 'Unknown';
        final isIncoming = state.uri.queryParameters['incoming'] == 'true';
        return ActiveCallScreen(
          phoneNumber: phoneNumber,
          isIncoming: isIncoming,
        );
      },
    ),
  ],
);
