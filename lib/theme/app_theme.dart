import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static final light = _build(
    ColorScheme.fromSeed(seedColor: const Color(0xFF5937B1)).copyWith(
      primary: const Color(0xFF5937B1),
      onPrimary: Colors.white,
      surface: const Color(0xFFF8F7FB),
      onSurface: const Color(0xFF221C3A),
      surfaceContainerLowest: Colors.white,
      surfaceContainerHighest: const Color(0xFFF0ECF8),
      outlineVariant: const Color(0xFFE6E0F0),
      onSurfaceVariant: const Color(0xFF605873),
      primaryContainer: const Color(0xFF2E2051),
      onPrimaryContainer: const Color(0xFFEDE4FF),
      secondaryContainer: const Color(0xFFE9E2FA),
      onSecondaryContainer: const Color(0xFF423458),
      tertiary: const Color(0xFF916000),
    ),
  );

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: const Color(0xFF5937B1),
      brightness: Brightness.dark,
    ).copyWith(
      primary: const Color(0xFFD2BCFF),
      onPrimary: const Color(0xFF382070),
      surface: const Color(0xFF171421),
      onSurface: const Color(0xFFF3EEF9),
      surfaceContainerLowest: const Color(0xFF231D30),
      surfaceContainerHighest: const Color(0xFF342A45),
      outlineVariant: const Color(0xFF4A405C),
      onSurfaceVariant: const Color(0xFFC9BDD8),
      primaryContainer: const Color(0xFF3D2B64),
      onPrimaryContainer: const Color(0xFFF1E6FF),
      secondaryContainer: const Color(0xFF48365F),
      onSecondaryContainer: const Color(0xFFF1E6FF),
      tertiary: const Color(0xFFF6C66C),
    ),
  );

  static ThemeData _build(ColorScheme colors) {
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
