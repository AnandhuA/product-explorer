import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'colors.dart';

abstract final class AppTheme {
  static final light = _build(Brightness.light, AppColors.light);
  static final dark = _build(Brightness.dark, AppColors.dark);

  static Color tint(BuildContext context, [int index = 0]) {
    final palette = Theme.of(context).brightness == Brightness.dark
        ? AppColors.dark
        : AppColors.light;
    return palette.tints[index % palette.tints.length];
  }

  static ThemeData _build(Brightness brightness, AppColors palette) {
    final colors =
        ColorScheme.fromSeed(
          seedColor: palette.accent,
          brightness: brightness,
        ).copyWith(
          surface: palette.background,
          surfaceContainerLowest: palette.card,
          onSurface: palette.text,
          onSurfaceVariant: palette.muted,
          primary: palette.accent,
          onPrimary: palette.onAccent,
          outline: palette.border,
          outlineVariant: palette.border,
        );
    final base = ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: palette.background,
    );
    final body = GoogleFonts.figtreeTextTheme(base.textTheme);
    return base.copyWith(
      textTheme: body.copyWith(
        headlineLarge: GoogleFonts.bricolageGrotesque(
          textStyle: body.headlineLarge,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: GoogleFonts.bricolageGrotesque(
          textStyle: body.headlineMedium,
          fontWeight: FontWeight.w800,
        ),
        titleLarge: GoogleFonts.bricolageGrotesque(
          textStyle: body.titleLarge,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
