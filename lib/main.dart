import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:my_first_app/presentation/views/screens/login_view.dart';
import 'package:my_first_app/core/theme/app_theme.dart';
import 'package:my_first_app/data/repositories/app_database.dart';
import 'package:my_first_app/presentation/viewmodels/providers.dart';
import 'package:my_first_app/core/security/security_service.dart';
import 'package:my_first_app/core/security/session_manager.dart';
import 'package:my_first_app/core/security/activity_tracker.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize security services
  final securityService = SecurityService();
  final sessionManager = SessionManager();

  // Check app integrity
  final isTampered = await securityService.isAppTampered();
  if (isTampered) {
    print('WARNING: App integrity check failed!');
    // Log security event
    await securityService.logSecurityEvent('app_tamper_detected', {
      'timestamp': DateTime.now().toIso8601String(),
    });
  }

  // Initialize the database first
  try {
    final database = AppDatabase();
    print('Database initialized successfully');

    runApp(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: RecipeCalculatorApp(
          securityService: securityService,
          sessionManager: sessionManager,
        ),
      ),
    );
  } catch (e) {
    print('Failed to initialize database: $e');
    // Still run the app, but with error handling
    runApp(
      RecipeCalculatorApp(
        securityService: securityService,
        sessionManager: sessionManager,
      ),
    );
  }
}

class RecipeCalculatorApp extends StatelessWidget {
  final SecurityService? securityService;
  final SessionManager? sessionManager;
  
  const RecipeCalculatorApp({
    super.key,
    this.securityService,
    this.sessionManager,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recipe Calculator Pro',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system, // Support both light and dark mode
      home: const ActivityTracker(
        child: LoginView(), // Start with login screen
      ),
    );
  }
}
