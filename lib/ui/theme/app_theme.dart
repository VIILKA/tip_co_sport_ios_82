import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData buildTheme() {
    const Color deepRed = Color(0xFF7A0019);
    const Color brightRed = Color(0xFFCC001E);
    const Color almostBlack = Color(0xFF0B0B0B);

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: brightRed,
      brightness: Brightness.dark,
      primary: brightRed,
      onPrimary: Colors.white,
      background: almostBlack,
      surface: const Color(0xFF171717),
    );

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: almostBlack,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: const CardThemeData(
        color: Color(0xFF1E1E1E),
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1C1C1C),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: brightRed, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: brightRed,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontWeight: FontWeight.bold),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
      ),
      extensions: <ThemeExtension<dynamic>>[
        AppGradients(
          headerGradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [brightRed, deepRed, Colors.black],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
      ],
    );
  }
}

class AppGradients extends ThemeExtension<AppGradients> {
  final LinearGradient headerGradient;

  const AppGradients({required this.headerGradient});

  @override
  ThemeExtension<AppGradients> copyWith({LinearGradient? headerGradient}) =>
      AppGradients(headerGradient: headerGradient ?? this.headerGradient);

  @override
  ThemeExtension<AppGradients> lerp(
    covariant ThemeExtension<AppGradients>? other,
    double t,
  ) {
    if (other is! AppGradients) return this;
    return AppGradients(
      headerGradient: LinearGradient.lerp(
        headerGradient,
        other.headerGradient,
        t,
      )!,
    );
  }
}
