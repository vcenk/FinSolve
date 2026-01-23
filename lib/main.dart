import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/router/app_router.dart';
import 'shared/theme/app_theme.dart';
import 'shared/constants/app_constants.dart';

/// Validates that Supabase credentials are properly configured.
/// Throws an error in debug mode if placeholder values are detected.
void _validateConfiguration() {
  final url = AppConstants.supabaseUrl;
  final key = AppConstants.supabaseAnonKey;

  final hasPlaceholderUrl = url.contains('your-project') || url.isEmpty;
  final hasPlaceholderKey = key.contains('your-anon-key') || key.isEmpty || key.length < 20;

  if (hasPlaceholderUrl || hasPlaceholderKey) {
    final message = '''
╔══════════════════════════════════════════════════════════════════╗
║                    CONFIGURATION ERROR                            ║
╠══════════════════════════════════════════════════════════════════╣
║  Supabase credentials are not properly configured.                ║
║                                                                   ║
║  Please set the following environment variables:                  ║
║    - SUPABASE_URL: Your Supabase project URL                     ║
║    - SUPABASE_ANON_KEY: Your Supabase anonymous key              ║
║                                                                   ║
║  Run with:                                                        ║
║  flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co  ║
║             --dart-define=SUPABASE_ANON_KEY=your_key             ║
╚══════════════════════════════════════════════════════════════════╝
''';

    if (kDebugMode) {
      // In debug mode, print warning but allow app to run for development
      debugPrint(message);
    } else {
      // In release mode, throw error to prevent running with invalid config
      throw StateError('Supabase credentials not configured. See console for details.');
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Validate configuration before initializing
  _validateConfiguration();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Supabase
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );

  runApp(
    const ProviderScope(
      child: FinGeniusApp(),
    ),
  );
}

class FinGeniusApp extends ConsumerWidget {
  const FinGeniusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'FinGenius',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
