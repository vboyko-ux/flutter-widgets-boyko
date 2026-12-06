import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/models/product.dart';
import 'package:mobile_widgets_app/models/user.dart';
import 'package:mobile_widgets_app/utils/mock_api.dart';
import 'package:mobile_widgets_app/utils/themes.dart';
import 'package:mobile_widgets_app/widgets/animated_counter.dart';
import 'package:mobile_widgets_app/widgets/product_card.dart';
import 'package:mobile_widgets_app/widgets/profile_widget.dart';
import 'package:mobile_widgets_app/widgets/shimmer.dart';

Widget _wrap(Widget child, {double width = 400}) => MaterialApp(
      theme: AppThemes.light(),
      home: Scaffold(body: Center(child: SizedBox(width: width, child: child))),
    );

const _user = User(id: 'u', name: 'Вадим Бойко', email: 'v@example.com');
final _bike = Product.fromJson(mockProductsJson.first);

void main() {
  group('ProfileWidget', () {
    testWidgets('compact: ім\'я, email, ініціали', (tester) async {
      await tester.pumpWidget(_wrap(const ProfileWidget(user: _user, isCompact: true)));
      expect(find.byKey(const ValueKey('profile_compact')), findsOneWidget);
      expect(find.text('Вадим Бойко'), findsOneWidget);
      expect(find.text('v@example.com'), findsOneWidget);
      expect(find.text('ВБ'), findsOneWidget);
    });

    testWidgets('expanded: роль і кнопка редагування', (tester) async {
      var edits = 0;
      await tester.pumpWidget(_wrap(SingleChildScrollView(child: ProfileWidget(user: _user, onEditPressed: () => edits++))));
      expect(find.byKey(const ValueKey('profile_expanded')), findsOneWidget);
      expect(find.text('Клієнт'), findsOneWidget);
      await tester.tap(find.text('Редагувати'));
      await tester.pumpAndSettle();
      expect(edits, 1);
    });

    testWidgets('responsive: вузький контейнер → компактний вигляд', (tester) async {
      await tester.pumpWidget(_wrap(const ProfileWidget(user: _user), width: 250));
      expect(find.byKey(const ValueKey('profile_compact')), findsOneWidget);
    });
  });

  group('AnimatedCounter', () {
    testWidgets('збільшує, не виходить за максимум, показує успіх', (tester) async {
      final values = <int>[];
      await tester.pumpWidget(_wrap(SingleChildScrollView(child: AnimatedCounter(maxValue: 2, onChanged: values.add))));
      String value() => tester.widget<Text>(find.byKey(const ValueKey('counter_value'))).data!;

      expect(value(), '0');
      await tester.tap(find.byTooltip('Збільшити'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Збільшити'));
      await tester.pumpAndSettle();
      expect(value(), '2');
      expect(find.text('Ціль досягнуто!'), findsOneWidget);
      final plus = tester.widget<IconButton>(find.widgetWithIcon(IconButton, Icons.add));
      expect(plus.onPressed, isNull, reason: 'на максимумі «+» вимкнено');

      await tester.tap(find.byTooltip('Скинути'));
      await tester.pumpAndSettle();
      expect(value(), '0');
      expect(values, [1, 2, 0]);
    });

    testWidgets('initialValue обрізається до maxValue; колір змінюється на максимумі', (tester) async {
      await tester.pumpWidget(_wrap(const SingleChildScrollView(child: AnimatedCounter(initialValue: 50, maxValue: 5, primaryColor: Color(0xFF1E88E5)))));
      await tester.pumpAndSettle();
      final text = tester.widget<Text>(find.byKey(const ValueKey('counter_value')));
      expect(text.data, '5');
      expect(text.style!.color, AppPalette.light.success);
    });

    test('RingPainter перемальовується лише при зміні даних', () {
      const a = RingPainter(progress: 0.5, color: Colors.red, track: Colors.grey);
      expect(a.shouldRepaint(const RingPainter(progress: 0.5, color: Colors.red, track: Colors.grey)), isFalse);
      expect(a.shouldRepaint(const RingPainter(progress: 0.6, color: Colors.red, track: Colors.grey)), isTrue);
    });
  });

  group('ProductCard', () {
    Widget card({bool fav = false, int inCart = 0, VoidCallback? onFav, VoidCallback? onAdd, Product? p}) => _wrap(
          SizedBox(height: 330, child: ProductCard(product: p ?? _bike, isFavorite: fav, inCart: inCart, onFavoriteToggle: onFav, onAddToCart: onAdd)),
          width: 300,
        );

    testWidgets('рендерить назву, ціну, рейтинг', (tester) async {
      await tester.pumpWidget(card());
      expect(find.text(_bike.title), findsOneWidget);
      expect(find.text(_bike.priceLabel), findsOneWidget);
      expect(find.text('4.7'), findsOneWidget);
    });

    testWidgets('кнопки: обране і кошик', (tester) async {
      var fav = 0, add = 0;
      await tester.pumpWidget(card(onFav: () => fav++, onAdd: () => add++));
      await tester.tap(find.byKey(ValueKey('fav_${_bike.id}')));
      await tester.tap(find.byKey(ValueKey('add_${_bike.id}')));
      await tester.pumpAndSettle();
      expect((fav, add), (1, 1));
    });

    testWidgets('swipe перемикає обране, картка лишається', (tester) async {
      var fav = 0;
      await tester.pumpWidget(card(onFav: () => fav++));
      await tester.drag(find.byType(ProductCard), const Offset(250, 0));
      await tester.pumpAndSettle();
      expect(fav, 1);
      expect(find.byType(ProductCard), findsOneWidget);
    });

    testWidgets('зміна isFavorite запускає анімацію серця', (tester) async {
      await tester.pumpWidget(card());
      expect(find.byIcon(Icons.favorite_border), findsOneWidget);
      await tester.pumpWidget(card(fav: true));
      await tester.pump(const Duration(milliseconds: 150));
      final scale = tester.widget<ScaleTransition>(
        find.ancestor(of: find.byIcon(Icons.favorite), matching: find.byType(ScaleTransition)).first,
      );
      expect(scale.scale.value, greaterThan(1.0));
      await tester.pumpAndSettle();
    });

    testWidgets('натискання на ілюстрацію відкриває zoom', (tester) async {
      await tester.pumpWidget(card());
      await tester.tap(find.byKey(ValueKey('art_${_bike.id}')));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsOneWidget);
      await tester.tap(find.byTooltip('Закрити'));
      await tester.pumpAndSettle();
      expect(find.byType(InteractiveViewer), findsNothing);
    });

    testWidgets('немає в наявності → кнопка вимкнена', (tester) async {
      final chain = Product.fromJson(mockProductsJson.firstWhere((j) => j['stock'] == 0));
      await tester.pumpWidget(card(p: chain, onAdd: () {}));
      expect(find.text('Немає в наявності'), findsOneWidget);
    });

    testWidgets('loading: скелетон із shimmer', (tester) async {
      await tester.pumpWidget(_wrap(const SizedBox(height: 330, child: ProductCard.loading()), width: 300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(Shimmer), findsOneWidget);
      expect(find.byType(ShimmerBox), findsNWidgets(4));
    });
  });
}
