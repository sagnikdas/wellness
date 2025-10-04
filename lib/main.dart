import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, PlatformDispatcher;
import 'dart:io' show Platform;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'core/themes/app_theme.dart';
import 'features/break_reminder/providers/break_reminder_provider.dart';
import 'features/water_tracker/providers/water_tracking_provider.dart';
import 'features/posture_monitor/providers/posture_provider.dart';
import 'features/exercise/providers/exercise_provider.dart';
import 'features/analytics/providers/analytics_provider.dart';
import 'providers/theme_provider.dart';
import 'shared/services/notification_service.dart';
import 'features/break_reminder/services/break_reminder_service.dart';
import 'shared/widgets/main_screen.dart';

Future<void> initializeApp() async {
  // Initialize Hive for local storage
  await Hive.initFlutter();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Global error handler for Flutter framework errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('FlutterError:\n${details.toString()}');
  };

  // Global error handler for all other errors
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught error:\n$error');
    debugPrint('Stack trace:\n$stack');
    return true;
  };

  await initializeApp();

  // Initialize workmanager for background tasks only on Android and iOS
  // Temporarily disabled due to compatibility issues
  /*
  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );
  }
  */

  // Initialize notification service
  await NotificationService().init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => BreakReminderProvider()),
        ChangeNotifierProvider(create: (_) => WaterTrackingProvider()),
        ChangeNotifierProvider(create: (_) => PostureProvider()),
        ChangeNotifierProvider(create: (_) => ExerciseProvider()),
        ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Wellness App',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const MainScreen(),
          );
        },
      ),
    );
  }
}
