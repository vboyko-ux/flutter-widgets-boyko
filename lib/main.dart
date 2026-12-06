import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'utils/app_scope.dart';
import 'utils/app_state.dart';
import 'utils/constants.dart';
import 'utils/mock_api.dart';
import 'utils/themes.dart';

void main() {
  // Для демонстрації скелетона на web: ?latency=5000 — «повільна мережа».
  final latency = int.tryParse(Uri.base.queryParameters['latency'] ?? '') ?? 1600;
  runApp(MobileWidgetsApp(state: AppState(api: MockShopApi(latency: Duration(milliseconds: latency)))..loadProducts()));
}

/// Корінь застосунку: стан → [AppScope] → [MaterialApp].
class MobileWidgetsApp extends StatelessWidget {
  final AppState state;
  const MobileWidgetsApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      // MaterialApp перебудовується лише при зміні теми, а не кошика.
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: state.themeModeListenable,
        builder: (context, mode, _) => MaterialApp(
          title: AppStrings.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppThemes.light(),
          darkTheme: AppThemes.dark(),
          themeMode: mode,
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
