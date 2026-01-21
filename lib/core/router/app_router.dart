import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/home_screen.dart';
import '../../features/scan/scan_screen.dart';
import '../../features/solve/solution_screen.dart';
import '../../features/calculators/calculators_screen.dart';
import '../../features/calculators/tvm_calculator_screen.dart';
import '../../features/calculators/bond_calculator_screen.dart';
import '../../features/calculators/npv_calculator_screen.dart';
import '../../features/calculators/capm_calculator_screen.dart';
import '../../features/calculators/ratio_calculator_screen.dart';
import '../../features/progress/progress_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/tutor/tutor_chat_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/onboarding_screen.dart';
import '../providers/auth_provider.dart';

/// Route names for the app
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String login = '/login';
  static const String home = '/home';
  static const String scan = '/scan';
  static const String solution = '/solution';
  static const String calculators = '/calculators';
  static const String tvmCalculator = '/calculators/tvm';
  static const String bondCalculator = '/calculators/bond';
  static const String npvCalculator = '/calculators/npv';
  static const String capmCalculator = '/calculators/capm';
  static const String ratioCalculator = '/calculators/ratios';
  static const String progress = '/progress';
  static const String settings = '/settings';
  static const String tutor = '/tutor';
}

/// Main navigation shell with bottom navigation
class MainShell extends StatelessWidget {
  const MainShell({
    required this.child,
    required this.currentIndex,
    super.key,
  });

  final Widget child;
  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go(AppRoutes.home);
              break;
            case 1:
              context.go(AppRoutes.scan);
              break;
            case 2:
              context.go(AppRoutes.progress);
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon: Icon(Icons.camera_alt),
            label: 'Scan',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}

/// App router provider
final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: AppRoutes.home,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isOnAuthRoute = state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.onboarding;

      // If not logged in and not on auth route, redirect to onboarding
      // For MVP, we'll allow anonymous access
      // if (!isLoggedIn && !isOnAuthRoute) {
      //   return AppRoutes.onboarding;
      // }

      return null;
    },
    routes: [
      // Onboarding
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),

      // Login
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),

      // Main Shell Routes
      ShellRoute(
        builder: (context, state, child) {
          int index = 0;
          if (state.matchedLocation.startsWith(AppRoutes.scan)) {
            index = 1;
          } else if (state.matchedLocation.startsWith(AppRoutes.progress)) {
            index = 2;
          }
          return MainShell(currentIndex: index, child: child);
        },
        routes: [
          // Home
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomeScreen(),
          ),

          // Scan
          GoRoute(
            path: AppRoutes.scan,
            builder: (context, state) => const ScanScreen(),
          ),

          // Progress
          GoRoute(
            path: AppRoutes.progress,
            builder: (context, state) => const ProgressScreen(),
          ),
        ],
      ),

      // Solution Screen (outside shell - no bottom nav)
      GoRoute(
        path: AppRoutes.solution,
        builder: (context, state) {
          final problemId = state.extra as String?;
          return SolutionScreen(problemId: problemId);
        },
      ),

      // Tutor Chat
      GoRoute(
        path: AppRoutes.tutor,
        builder: (context, state) {
          final problemId = state.extra as String?;
          return TutorChatScreen(problemId: problemId ?? '');
        },
      ),

      // Calculators
      GoRoute(
        path: AppRoutes.calculators,
        builder: (context, state) => const CalculatorsScreen(),
        routes: [
          GoRoute(
            path: 'tvm',
            builder: (context, state) => const TVMCalculatorScreen(),
          ),
          GoRoute(
            path: 'bond',
            builder: (context, state) => const BondCalculatorScreen(),
          ),
          GoRoute(
            path: 'npv',
            builder: (context, state) => const NPVCalculatorScreen(),
          ),
          GoRoute(
            path: 'capm',
            builder: (context, state) => const CAPMCalculatorScreen(),
          ),
          GoRoute(
            path: 'ratios',
            builder: (context, state) => const RatioCalculatorScreen(),
          ),
        ],
      ),

      // Settings
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
});
