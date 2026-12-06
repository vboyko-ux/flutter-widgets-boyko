import 'package:flutter/widgets.dart';

import 'app_state.dart';

/// Передає [AppState] вниз по дереву віджетів без сторонніх пакетів.
///
/// [InheritedNotifier] сам перебудовує залежні віджети, коли AppState
/// викликає `notifyListeners()`.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  /// Читання зі підпискою: віджет перебудується при зміні стану.
  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope не знайдено над цим віджетом');
    return scope!.notifier!;
  }

  /// Читання без підписки — для обробників натискань.
  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope не знайдено над цим віджетом');
    return scope!.notifier!;
  }
}
