import 'package:flutter/material.dart';

import 'constants.dart';

/// Додаткові кольори дизайн-системи, яких немає в [ColorScheme].
/// Віджети читають їх через `Theme.of(context).extension<AppPalette>()`,
/// тому зміна теми змінює вигляд усіх компонентів одразу.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color success;
  final Color favorite;
  final Color shimmerBase;
  final Color shimmerHighlight;
  final Gradient headerGradient;

  const AppPalette({
    required this.success,
    required this.favorite,
    required this.shimmerBase,
    required this.shimmerHighlight,
    required this.headerGradient,
  });

  static const light = AppPalette(
    success: Color(0xFF2E7D32),
    favorite: Color(0xFFE53935),
    shimmerBase: Color(0xFFE3E7EC),
    shimmerHighlight: Color(0xFFF7F9FB),
    headerGradient: LinearGradient(colors: [Color(0xFF0B6E4F), Color(0xFF14A37F)]),
  );

  static const dark = AppPalette(
    success: Color(0xFF81C784),
    favorite: Color(0xFFFF6E6E),
    shimmerBase: Color(0xFF2A3036),
    shimmerHighlight: Color(0xFF3A424A),
    headerGradient: LinearGradient(colors: [Color(0xFF0A4D39), Color(0xFF0F7A5E)]),
  );

  /// Безпечне отримання: якщо розширення не задане — світла палітра.
  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? light;

  @override
  AppPalette copyWith({Color? success, Color? favorite, Color? shimmerBase, Color? shimmerHighlight, Gradient? headerGradient}) =>
      AppPalette(
        success: success ?? this.success,
        favorite: favorite ?? this.favorite,
        shimmerBase: shimmerBase ?? this.shimmerBase,
        shimmerHighlight: shimmerHighlight ?? this.shimmerHighlight,
        headerGradient: headerGradient ?? this.headerGradient,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      success: Color.lerp(success, other.success, t)!,
      favorite: Color.lerp(favorite, other.favorite, t)!,
      shimmerBase: Color.lerp(shimmerBase, other.shimmerBase, t)!,
      shimmerHighlight: Color.lerp(shimmerHighlight, other.shimmerHighlight, t)!,
      headerGradient: Gradient.lerp(headerGradient, other.headerGradient, t)!,
    );
  }
}

abstract final class AppThemes {
  static const Color seed = Color(0xFF0B6E4F);

  static ThemeData light() => _build(Brightness.light, AppPalette.light);
  static ThemeData dark() => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette palette) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      extensions: [palette],
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.m)),
        margin: EdgeInsets.zero,
      ),
      chipTheme: ChipThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.l))),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      textTheme: const TextTheme(
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}
