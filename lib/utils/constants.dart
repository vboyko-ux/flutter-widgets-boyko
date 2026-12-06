/// Дизайн-токени: відступи, радіуси, тривалості й точки перелому.
/// Усі віджети беруть розміри звідси, а не з «магічних чисел».
abstract final class Insets {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 12;
  static const double l = 16;
  static const double xl = 24;
}

abstract final class Radii {
  static const double s = 8;
  static const double m = 14;
  static const double l = 22;
}

/// (Не `Durations`, бо так уже названо клас у package:flutter/material.)
abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 600);
  static const Duration shimmer = Duration(milliseconds: 1300);
}

/// Точки перелому адаптивного макета (ширина в логічних пікселях).
abstract final class Breakpoints {
  static const double compact = 360;
  static const double medium = 600;
  static const double expanded = 900;
}

abstract final class AppStrings {
  static const String appTitle = 'ВелоМайстерня';
  static const String author = 'Бойко Вадим, АЛК-43';
}
