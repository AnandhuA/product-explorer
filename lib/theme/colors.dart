import 'dart:ui';

class AppColors {
  const AppColors._({
    required this.background,
    required this.card,
    required this.text,
    required this.muted,
    required this.accent,
    required this.onAccent,
    required this.border,
    required this.tints,
  });

  final Color background;
  final Color card;
  final Color text;
  final Color muted;
  final Color accent;
  final Color onAccent;
  final Color border;
  final List<Color> tints;

  static const light = AppColors._(
    background: Color(0xFFF5F3F8),
    card: Color(0xFFFFFFFF),
    text: Color(0xFF1E1630),
    muted: Color(0xFF665E78),
    accent: Color(0xFF5A35D6),
    onAccent: Color(0xFFFFFFFF),
    border: Color(0xFFE3DEEC),
    tints: [
      Color(0xFFD5EFE3),
      Color(0xFFF6E0D3),
      Color(0xFFE9E2F5),
      Color(0xFFF7D7DC),
    ],
  );

  static const dark = AppColors._(
    background: Color(0xFF000000),
    card: Color(0xFF1F1930),
    text: Color(0xFFF4F0FF),
    muted: Color(0xFFADA5C2),
    accent: Color(0xFFC3AEFF),
    onAccent: Color(0xFF1A1030),
    border: Color(0xFF332B49),
    tints: [
      Color(0xFF213D38),
      Color(0xFF43302F),
      Color(0xFF342A50),
      Color(0xFF47283A),
    ],
  );

  static const imageShadow = Color(0x40141020);
}
