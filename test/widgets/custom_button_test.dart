import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/utils/themes.dart';
import 'package:mobile_widgets_app/widgets/custom_button.dart';

Widget _wrap(Widget child) => MaterialApp(theme: AppThemes.light(), home: Scaffold(body: Center(child: child)));

void main() {
  group('CustomButton Widget Tests', () {
    testWidgets('should render text correctly', (tester) async {
      await tester.pumpWidget(_wrap(const CustomButton(text: 'Купити')));
      expect(find.text('Купити'), findsOneWidget);
    });

    testWidgets('should call onPressed when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_wrap(CustomButton(text: 'Купити', onPressed: () => taps++)));
      await tester.tap(find.byType(CustomButton));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('should show loading state', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_wrap(CustomButton(text: 'Купити', isLoading: true, icon: const Icon(Icons.add), onPressed: () => taps++)));
      expect(find.byKey(const ValueKey('custom_button_loader')), findsOneWidget);
      expect(find.byIcon(Icons.add), findsNothing, reason: 'іконку замінює індикатор');
      await tester.tap(find.byType(CustomButton));
      await tester.pump(const Duration(milliseconds: 300)); // індикатор крутиться безкінечно — без pumpAndSettle
      expect(taps, 0, reason: 'під час завантаження натискання ігнорується');
    });

    testWidgets('disabled when onPressed is null', (tester) async {
      await tester.pumpWidget(_wrap(const CustomButton(text: 'Недоступно')));
      final ink = tester.widget<InkWell>(find.byType(InkWell));
      expect(ink.onTap, isNull);
    });

    testWidgets('each style uses its own colors from theme', (tester) async {
      final scheme = AppThemes.light().colorScheme;
      final expected = {
        CustomButtonStyle.primary: scheme.primary,
        CustomButtonStyle.secondary: scheme.secondaryContainer,
        CustomButtonStyle.danger: scheme.error,
        CustomButtonStyle.outline: Colors.transparent,
      };
      for (final e in expected.entries) {
        await tester.pumpWidget(_wrap(CustomButton(text: e.key.name, style: e.key, onPressed: () {})));
        final material = tester.widget<Material>(find.descendant(of: find.byType(CustomButton), matching: find.byType(Material)));
        expect(material.color, e.value, reason: e.key.name);
      }
    });

    testWidgets('has accessible semantics label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(CustomButton(text: 'Зберегти', isLoading: true, onPressed: () {})));
      expect(find.bySemanticsLabel('Зберегти, триває завантаження'), findsOneWidget);
      handle.dispose();
    });
  });
}
