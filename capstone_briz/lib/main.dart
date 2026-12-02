
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'services/event_seed.dart';
import 'services/auth_service.dart';
import 'services/theme_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    debugPrint('MAIN: Initializing Firebase...');

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    debugPrint('MAIN: Firebase initialized successfully.');

    final user = await AuthService.ensureSignedIn();

    debugPrint('MAIN: Authentication complete.');
    debugPrint('MAIN: User UID = ${user.uid}');

    await EventSeed.seedEvents();

    runApp(const SchoolEventRsvpApp());
  } catch (e, stackTrace) {
    debugPrint('MAIN ERROR: $e');
    debugPrint('$stackTrace');

    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'App initialization failed.\n\n$e',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SchoolEventRsvpApp extends StatelessWidget {
  const SchoolEventRsvpApp({super.key});

  static const Color purple = Color(0xFF5B4BDB);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.instance,
      builder: (context, child) {
        return MaterialApp(
          title: 'School Event RSVP',
          debugShowCheckedModeBanner: false,

          themeMode: ThemeController.instance.themeMode,

          // LIGHT THEME
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: purple,
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFF5F4FA),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFF5F4FA),
              foregroundColor: Color(0xFF211B48),
              elevation: 0,
            ),
            cardTheme: CardThemeData(
              color: Colors.white,
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          // DARK THEME
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: purple,
              brightness: Brightness.dark,
              surface: const Color(0xFF1E1B2E),
            ),
            scaffoldBackgroundColor: const Color(0xFF12111B),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF12111B),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            cardTheme: CardThemeData(
              color: const Color(0xFF1E1B2E),
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: const Color(0xFF292638),
              hintStyle: const TextStyle(
                color: Colors.white54,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          home: const HomeScreen(),
        );
      },
    );
  }
}
