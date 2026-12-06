import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/models/product.dart';
import 'package:mobile_widgets_app/models/user.dart';
import 'package:mobile_widgets_app/utils/app_state.dart';
import 'package:mobile_widgets_app/utils/mock_api.dart';

Future<AppState> _loaded({int maxCart = 10}) async {
  final s = AppState(api: const MockShopApi(latency: Duration.zero), maxCartItems: maxCart);
  await s.loadProducts();
  return s;
}

Product _byId(AppState s, String id) => s.products.firstWhere((p) => p.id == id);

void main() {
  group('Моделі', () {
    test('Product: JSON туди й назад зберігає дані', () {
      final p = Product.fromJson(mockProductsJson.first);
      expect(Product.fromJson(p.toJson()).toJson(), p.toJson());
      expect(p.priceLabel, '14 990 грн');
    });

    test('Product: від\'ємна ціна — FormatException', () {
      expect(() => Product.fromJson({...mockProductsJson.first, 'price': -1}), throwsFormatException);
    });

    test('User: ініціали, валідація, copyWith', () {
      const u = User(id: '1', name: 'вадим бойко', email: 'v@e.com');
      expect(u.initials, 'ВБ');
      expect(User.validateEmail('abc'), isNotNull);
      expect(User.validateEmail('a@b.ua'), isNull);
      expect(User.validateName(' '), isNotNull);
      expect(u.copyWith(name: 'Інше').email, 'v@e.com');
      expect(User.fromJson(u.toJson()), u);
    });
  });

  group('AppState', () {
    test('loadProducts: isLoading під час запиту, потім дані й користувач', () async {
      final s = AppState(api: const MockShopApi(latency: Duration(milliseconds: 10)));
      final f = s.loadProducts();
      expect(s.isLoading, isTrue);
      await f;
      expect(s.isLoading, isFalse);
      expect(s.products, hasLength(mockProductsJson.length));
      expect(s.currentUser?.name, 'Вадим Бойко');
    });

    test('loadProducts: помилка API → error, без падіння', () async {
      final s = AppState(api: const MockShopApi(latency: Duration.zero, failProducts: true));
      await s.loadProducts();
      expect(s.error, contains('503'));
      expect(s.products, isEmpty);
    });

    test('toggleFavorite: immutable — стара колекція не змінюється', () async {
      final s = await _loaded();
      var notified = 0;
      s.addListener(() => notified++);
      final before = s.favoriteProducts;
      final p = _byId(s, 'p-01');
      s.toggleFavorite(p);
      expect(before, isEmpty, reason: 'стару колекцію не мутовано');
      expect(s.isFavorite(p), isTrue);
      expect(() => s.favoriteProducts.add(p), throwsUnsupportedError);
      s.toggleFavorite(p);
      expect(s.isFavorite(p), isFalse);
      expect(notified, 2);
    });

    test('addToCart: успіх, ліміт складу, немає в наявності', () async {
      final s = await _loaded();
      final bike = _byId(s, 'p-02'); // stock 1
      expect(s.addToCart(bike), isNull);
      expect(s.addToCart(bike), contains('лише 1'));
      expect(s.addToCart(_byId(s, 'p-04')), contains('немає в наявності'));
      expect(s.cartItemsCount, 1);
      expect(s.cartTotal, bike.price);
      expect(() => s.cart['x'] = 1, throwsUnsupportedError);
    });

    test('addToCart: ліміт кошика', () async {
      final s = await _loaded(maxCart: 2);
      final bottle = _byId(s, 'p-09');
      s.addToCart(bottle);
      s.addToCart(bottle);
      expect(s.addToCart(bottle), contains('максимум'));
    });

    test('removeFromCart і clearCart', () async {
      final s = await _loaded();
      final bottle = _byId(s, 'p-09');
      s.addToCart(bottle);
      s.addToCart(bottle);
      s.removeFromCart(bottle);
      expect(s.quantityOf(bottle), 1);
      s.removeFromCart(bottle);
      expect(s.quantityOf(bottle), 0);
      s.removeFromCart(bottle); // нічого не ламає
      s.addToCart(bottle);
      s.clearCart();
      expect(s.cartItemsCount, 0);
    });

    test('updateProfile: валідація і успіх', () async {
      final s = await _loaded();
      expect(s.updateProfile(name: 'В', email: 'v@e.com'), isNotNull);
      expect(s.updateProfile(name: 'Вадим', email: 'bad'), 'Некоректний email');
      expect(s.updateProfile(name: ' Вадим Б. ', email: 'new@e.com'), isNull);
      expect(s.currentUser!.name, 'Вадим Б.');
    });

    test('updateProfile без користувача', () {
      final s = AppState();
      expect(s.updateProfile(name: 'Вадим', email: 'v@e.com'), isNotNull);
    });

    test('toggleTheme перемикає ValueNotifier теми', () {
      final s = AppState();
      s.toggleTheme();
      expect(s.themeModeListenable.value, ThemeMode.dark);
      s.toggleTheme();
      expect(s.themeMode, ThemeMode.light);
      s.dispose();
    });
  });
}
