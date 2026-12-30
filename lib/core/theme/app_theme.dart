import 'package:flutter/material.dart';

/// Tema Material Design 3 (claro y oscuro): verde bosque como color principal,
/// naranja atardecer para las acciones destacadas y azul cielo para la información.
abstract final class AppTheme {
  static const bosqueOscuro = Color(0xFF0E4433);
  static const bosque = Color(0xFF227457);
  static const rojoOscuro = Color(0xFF7E1712);
  static const rojo = Color(0xFFBA2D25);

  static ThemeData get light => _build(_claro);
  static ThemeData get dark => _build(_oscuro);

  static ColorScheme get _claro => ColorScheme.fromSeed(seedColor: bosque).copyWith(
        primary: const Color(0xFF1C6B4E),
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFD3EFDF),
        onPrimaryContainer: const Color(0xFF0A3D2A),
        secondary: const Color(0xFFB0511A),
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFFCE1CF),
        onSecondaryContainer: const Color(0xFF5A2605),
        tertiary: const Color(0xFF22658C),
        onTertiary: Colors.white,
        tertiaryContainer: const Color(0xFFD4EAF8),
        onTertiaryContainer: const Color(0xFF07344F),
        error: const Color(0xFFB3261E),
        onError: Colors.white,
        errorContainer: const Color(0xFFFCE0DD),
        onErrorContainer: const Color(0xFF6B0F0A),
        surface: const Color(0xFFF6F5EF),
        onSurface: const Color(0xFF17221C),
        onSurfaceVariant: const Color(0xFF4B5A51),
        surfaceContainerLowest: Colors.white,
        surfaceContainerLow: Colors.white,
        surfaceContainer: const Color(0xFFF0EFE8),
        surfaceContainerHigh: const Color(0xFFEAE9E1),
        surfaceContainerHighest: const Color(0xFFE6E9DF),
        outline: const Color(0xFF75847A),
        outlineVariant: const Color(0xFFDFE1D8),
      );

  static ColorScheme get _oscuro =>
      ColorScheme.fromSeed(seedColor: bosque, brightness: Brightness.dark).copyWith(
        primary: const Color(0xFF7FD6AB),
        onPrimary: const Color(0xFF003824),
        primaryContainer: const Color(0xFF1E4C39),
        onPrimaryContainer: const Color(0xFFBDF2D6),
        secondary: const Color(0xFFFFB183),
        onSecondary: const Color(0xFF4F2000),
        secondaryContainer: const Color(0xFF34493E),
        onSecondaryContainer: const Color(0xFFDDEFE4),
        tertiary: const Color(0xFF9BD0F2),
        onTertiary: const Color(0xFF00344F),
        tertiaryContainer: const Color(0xFF173F58),
        onTertiaryContainer: const Color(0xFFD1EAFB),
        error: const Color(0xFFFFB4AB),
        onError: const Color(0xFF690005),
        errorContainer: const Color(0xFF5E231F),
        onErrorContainer: const Color(0xFFFFDAD6),
        surface: const Color(0xFF0F1713),
        onSurface: const Color(0xFFE8F0EA),
        onSurfaceVariant: const Color(0xFFADBFB3),
        surfaceContainerLowest: const Color(0xFF0A100D),
        surfaceContainerLow: const Color(0xFF18231D),
        surfaceContainer: const Color(0xFF1B2721),
        surfaceContainerHigh: const Color(0xFF213029),
        surfaceContainerHighest: const Color(0xFF263630),
        outline: const Color(0xFF7D9085),
        outlineVariant: const Color(0xFF2B3B33),
      );

  static ThemeData _build(ColorScheme cs) {
    final radio = BorderRadius.circular(16);
    OutlineInputBorder borde(Color c, [double ancho = 1]) =>
        OutlineInputBorder(borderRadius: radio, borderSide: BorderSide(color: c, width: ancho));
    const boton = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: cs.surface,
      // Letra algo más grande que la de Material, para leer mejor al aire libre.
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontSize: 29, fontWeight: FontWeight.w800),
        headlineSmall: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        titleSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        bodyLarge: TextStyle(fontSize: 17),
        bodyMedium: TextStyle(fontSize: 15.5),
        bodySmall: TextStyle(fontSize: 13.5),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: cs.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: cs.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: cs.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.surfaceContainerLow,
        border: borde(cs.outlineVariant),
        enabledBorder: borde(cs.outlineVariant),
        focusedBorder: borde(cs.primary, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 54),
          textStyle: boton,
          shape: RoundedRectangleBorder(borderRadius: radio),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          textStyle: boton,
          side: BorderSide(color: cs.outline),
          shape: RoundedRectangleBorder(borderRadius: radio),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: cs.outlineVariant),
        backgroundColor: cs.surfaceContainerLow,
        selectedColor: cs.primaryContainer,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.secondary,
        foregroundColor: cs.onSecondary,
        extendedTextStyle: boton,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        backgroundColor: cs.surfaceContainerLow,
        indicatorColor: cs.primaryContainer,
      ),
      dividerTheme: DividerThemeData(color: cs.outlineVariant),
      dialogTheme: DialogThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}
