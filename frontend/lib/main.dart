import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'screens/splash_screen.dart';
import 'screens/landing_screen.dart';
import 'screens/pipeline_screen.dart';
import 'screens/input_selection_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/history_screen.dart';
import 'screens/outcome_dashboard_screen.dart';
import 'providers/pipeline_provider.dart';

void main() {
  runZonedGuarded(() {
    // Suppress animate_do debug spam (fires on every animation frame)
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null && message.startsWith('animate:')) return;
      if (kDebugMode) print(message);
    };

    runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => PipelineProvider()),
        ],
        child: const OpsMindApp(),
      ),
    );
  }, (error, stack) {
    debugPrint('GLOBAL ERROR: $error');
  }, zoneSpecification: ZoneSpecification(
    print: (Zone self, ZoneDelegate parent, Zone zone, String message) {
      if (message.startsWith('animate:')) return;
      parent.print(zone, message);
    },
  ));
}

class OpsMindApp extends StatelessWidget {
  const OpsMindApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      title: 'OPSMIND CORE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/splash',
      routes: {
        '/splash': (context) => const SplashScreen(),
        '/': (context) => const LandingScreen(),
        '/auth': (context) => const AuthScreen(),
        '/input': (context) => const InputSelectionScreen(),
        '/pipeline': (context) => const PipelineScreen(),
        '/history': (context) => const HistoryScreen(),
        '/outcome': (context) => const OutcomeDashboardScreen(),
      },
    );
  }
}
