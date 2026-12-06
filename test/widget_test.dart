// Інтеграційний сценарій ключових дій користувача (на рівні widget-тесту:
// увесь застосунок, справжній AppState, mock API із затримкою).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/main.dart';
import 'package:mobile_widgets_app/screens/profile_screen.dart';
import 'package:mobile_widgets_app/utils/app_state.dart';
import 'package:mobile_widgets_app/utils/mock_api.dart';
import 'package:mobile_widgets_app/widgets/shimmer.dart';

void main() {
  testWidgets('каталог → кошик → обране → профіль → редагування', (tester) async {
    tester.view.physicalSize = const Size(430, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final state = AppState(api: const MockShopApi(latency: Duration(milliseconds: 400)));
    await tester.pumpWidget(MobileWidgetsApp(state: state..loadProducts()));

    // 1. Поки йде завантаження — скелетони з shimmer.
    await tester.tap(find.text('Товари'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(Shimmer), findsWidgets);

    // 2. Дані прийшли — картки товарів.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.byType(Shimmer), findsNothing);
    expect(find.text('Міський велосипед «Дніпро 28»'), findsWidgets);

    // 3. Додавання в кошик оновлює кнопку й лічильник.
    await tester.tap(find.byKey(const ValueKey('add_p-01')));
    await tester.pumpAndSettle();
    expect(state.cartItemsCount, 1);
    expect(find.text('У кошику: 1'), findsOneWidget);

    // 4. Серце і свайп додають в обране.
    await tester.tap(find.byKey(const ValueKey('fav_p-01')));
    await tester.pumpAndSettle();
    await tester.drag(find.byKey(const ValueKey('swipe_p-02')), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(state.favoriteProducts.map((p) => p.id), ['p-01', 'p-02']);

    // 5. Профіль показує обране.
    await tester.tap(find.text('Профіль'));
    await tester.pumpAndSettle();
    final profile = find.byType(ProfileScreen);
    expect(find.descendant(of: profile, matching: find.text('Обране (2)')), findsOneWidget);

    // 6. Редагування з валідацією.
    await tester.tap(find.descendant(of: profile, matching: find.text('Редагувати')));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'не-email');
    await tester.tap(find.text('Зберегти'));
    await tester.pumpAndSettle();
    expect(find.text('Некоректний email'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'vadym.boyko@example.com');
    await tester.tap(find.text('Зберегти'));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();
    expect(state.currentUser!.email, 'vadym.boyko@example.com');
    expect(find.text('Профіль збережено'), findsOneWidget);
  });

  testWidgets('помилка сервера → повідомлення і «Повторити»', (tester) async {
    final state = AppState(api: const MockShopApi(latency: Duration.zero, failProducts: true));
    await tester.pumpWidget(MobileWidgetsApp(state: state..loadProducts()));
    await tester.pump();
    await tester.tap(find.text('Товари'));
    await tester.pumpAndSettle();
    expect(state.currentUser, isNotNull, reason: 'профіль завантажився попри збій каталогу');
    expect(find.textContaining('Не вдалося завантажити'), findsOneWidget);
    expect(find.text('Повторити'), findsOneWidget);
  });
}
