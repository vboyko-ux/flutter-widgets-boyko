import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;

import '../models/product.dart';
import '../models/user.dart';
import 'mock_api.dart';

/// Єдине джерело правди (single source of truth) для всього застосунку.
///
/// Правила:
/// * поля приватні, назовні — лише незмінні копії (`List.unmodifiable`);
/// * кожна зміна створює НОВУ колекцію (immutable update), а не мутує стару;
/// * методи, що можуть не спрацювати, повертають текст помилки
///   (validation) замість того, щоб кидати виняток у UI.
class AppState extends ChangeNotifier {
  AppState({this.api = const MockShopApi(), this.maxCartItems = 10});

  /// Джерело даних (mock або справжній бекенд з тим самим контрактом).
  final ShopApi api;
  final int maxCartItems;

  List<Product> _products = const [];
  List<Product> _favoriteProducts = const [];
  Map<String, int> _cart = const {};
  User? _currentUser;
  bool _isLoading = false;
  String? _error;
  /// Тема винесена в окремий ValueNotifier: MaterialApp слухає лише її,
  /// а не кожну зміну кошика (оптимізація перебудов).
  final ValueNotifier<ThemeMode> themeModeListenable = ValueNotifier(ThemeMode.light);

  // ---------- getters ----------
  List<Product> get products => _products;
  List<Product> get favoriteProducts => _favoriteProducts;
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ThemeMode get themeMode => themeModeListenable.value;
  Map<String, int> get cart => _cart;

  int get cartItemsCount => _cart.values.fold(0, (a, b) => a + b);

  double get cartTotal => _cart.entries.fold(0.0, (sum, e) {
        final p = _products.where((p) => p.id == e.key);
        return p.isEmpty ? sum : sum + p.first.price * e.value;
      });

  bool isFavorite(Product product) => _favoriteProducts.contains(product);
  int quantityOf(Product product) => _cart[product.id] ?? 0;

  // ---------- завантаження ----------
  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      // Профіль вантажимо незалежно: збій каталогу не ламає шапку з профілем.
      _currentUser ??= await api.fetchCurrentUser();
      _products = List.unmodifiable(await api.fetchProducts());
    } catch (e) {
      _error = 'Не вдалося завантажити каталог: ${e.toString().replaceFirst('Exception: ', '')}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------- обране ----------
  void toggleFavorite(Product product) {
    _favoriteProducts = isFavorite(product)
        ? List.unmodifiable(_favoriteProducts.where((p) => p != product))
        : List.unmodifiable([..._favoriteProducts, product]);
    notifyListeners();
  }

  // ---------- кошик ----------
  /// Додає одну одиницю товару. Повертає `null` при успіху або текст помилки.
  String? addToCart(Product product) {
    if (!product.inStock) return '«${product.title}» немає в наявності';
    if (quantityOf(product) >= product.stock) {
      return 'На складі лише ${product.stock} шт.';
    }
    if (cartItemsCount >= maxCartItems) {
      return 'У кошику вже максимум ($maxCartItems шт.)';
    }
    _cart = Map.unmodifiable({..._cart, product.id: quantityOf(product) + 1});
    notifyListeners();
    return null;
  }

  void removeFromCart(Product product) {
    final q = quantityOf(product);
    if (q == 0) return;
    final next = Map<String, int>.of(_cart);
    if (q == 1) {
      next.remove(product.id);
    } else {
      next[product.id] = q - 1;
    }
    _cart = Map.unmodifiable(next);
    notifyListeners();
  }

  void clearCart() {
    if (_cart.isEmpty) return;
    _cart = const {};
    notifyListeners();
  }

  // ---------- профіль ----------
  /// Оновлює профіль після валідації. Повертає текст помилки або `null`.
  String? updateProfile({required String name, required String email}) {
    final error = User.validateName(name) ?? User.validateEmail(email);
    if (error != null) return error;
    final user = _currentUser;
    if (user == null) return 'Користувач не завантажений';
    _currentUser = user.copyWith(name: name.trim(), email: email.trim());
    notifyListeners();
    return null;
  }

  void toggleTheme() {
    themeModeListenable.value = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  @override
  void dispose() {
    themeModeListenable.dispose();
    super.dispose();
  }
}
