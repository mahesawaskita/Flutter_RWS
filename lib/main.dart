import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'screen/auth_wrapper.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeDateFormatting('id_ID', null);
  await RwsRacingApp.loadTheme();

  runApp(const RwsRacingApp());
}

class RwsRacingApp extends StatelessWidget {
  const RwsRacingApp({super.key});

  static const String _themePrefKey = 'rws_theme_mode';

  // Pengaturan tema global (tersimpan permanen di SharedPreferences)
  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  // Pengaturan tab aktif pada beranda (0: Beranda, 1: Layanan, 2: Riwayat, 3: Toko)
  static final ValueNotifier<int> homeTabNotifier = ValueNotifier<int>(0);

  static const Color teal = RwsTheme.teal;
  static const Color navy = RwsTheme.navy;

  static Future<void> loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_themePrefKey);
      if (saved == 'dark') {
        themeNotifier.value = ThemeMode.dark;
      } else {
        themeNotifier.value = ThemeMode.light;
      }
    } catch (_) {
      // Abaikan jika gagal membaca preferensi lokal
    }
  }

  static Future<void> setThemeMode(ThemeMode mode) async {
    themeNotifier.value = mode;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _themePrefKey,
        mode == ThemeMode.dark ? 'dark' : 'light',
      );
    } catch (_) {
      // Abaikan jika gagal menyimpan preferensi lokal
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'RWS Racing',
          themeMode: currentTheme,
          theme: RwsTheme.lightTheme,
          darkTheme: RwsTheme.darkTheme,
          home: const AuthWrapper(),
        );
      },
    );
  }
}
