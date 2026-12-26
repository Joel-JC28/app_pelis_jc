import 'package:material_ui/material_ui.dart';

final ValueNotifier<ThemeMode> modoTemaAplicacion = ValueNotifier(
  ThemeMode.dark,
);

class TemaAplicacion {
  static const Color accent = Color(0xFFE50914);

  static ThemeData get claro => _crear(Brightness.light);
  static ThemeData get oscuro => _crear(Brightness.dark);

  static ThemeData _crear(Brightness brillo) {
    final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: brillo);
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: brillo == Brightness.dark
          ? const Color(0xFF0B0B11)
          : null,
      useMaterial3: true,
      appBarTheme: const AppBarTheme(centerTitle: false),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
