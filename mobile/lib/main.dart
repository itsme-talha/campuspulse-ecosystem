import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/coordinator/coordinator_shell.dart';
import 'screens/student/student_shell.dart';
import 'widgets/tactile_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const CampusPulseApp());
}

class CampusPulseApp extends StatelessWidget {
  const CampusPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AppAuthProvider())],
      child: MaterialApp(
        title: 'CampusPulse',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: '/',
        routes: {
          '/': (_) => const SplashScreen(),
          '/role_gate': (_) => const _RoleGatekeeper(),
        },
      ),
    );
  }
}

class _RoleGatekeeper extends StatelessWidget {
  const _RoleGatekeeper();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AppAuthProvider>();

    if (auth.initializing) {
      return const Scaffold(
        body: TactileBackground(
          child: Center(
            child: CircularProgressIndicator(color: AppColors.deepSlate),
          ),
        ),
      );
    }

    final user = auth.user;
    if (user == null) {
      return const LoginScreen();
    }

    if (user.needsOnboarding) {
      return const OnboardingScreen();
    }

    if (user.isCoordinator) {
      return const CoordinatorShell();
    }

    return const StudentShell();
  }
}
