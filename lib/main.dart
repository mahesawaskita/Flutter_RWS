import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'firebase_options.dart';
import 'screen/auth_wrapper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('id_ID', null);

  runApp(const RwsRacingApp());
}

class RwsRacingApp extends StatelessWidget {
  const RwsRacingApp({super.key});

  // Pengaturan tema global
  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  static const Color teal = Color(0xFF105A6A);
  static const Color navy = Color(0xFF102F49);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'RWS Racing',
          themeMode: currentTheme,

          // TEMA TERANG
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF5F7F8),
            colorScheme: ColorScheme.fromSeed(
              seedColor: teal,
              brightness: Brightness.light,
              surface: Colors.white,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              foregroundColor: navy,
              elevation: 0,
            ),
            cardColor: Colors.white,
          ),

          // TEMA GELAP
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121C26),
            colorScheme: ColorScheme.fromSeed(
              seedColor: teal,
              brightness: Brightness.dark,
              surface: const Color(0xFF1D2B38),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1D2B38),
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            cardColor: const Color(0xFF1D2B38),
          ),

          home: const AuthWrapper(),
        );
      },
    );
  }
}
