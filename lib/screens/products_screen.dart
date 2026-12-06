import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/app_scope.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/product_card.dart';

/// Каталог: фільтр за категорією, адаптивна сітка, скелетон під час
/// завантаження, повідомлення про помилку з кнопкою «Повторити».
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  ProductCategory? _category;
  bool _onlyFavorites = false;

  void _add(Product p) {
    final state = AppScope.read(context);
    final error = state.addToCart(p);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(error ?? 'Додано: ${p.title}'),
        backgroundColor: error == null ? null : Theme.of(context).colorScheme.error,
      ));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    final filters = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Insets.l, vertical: Insets.s),
      child: Row(children: [
        ChoiceChip(label: const Text('Усі'), selected: _category == null && !_onlyFavorites, onSelected: (_) => setState(() {
              _category = null;
              _onlyFavorites = false;
            })),
        for (final c in ProductCategory.values) ...[
          const SizedBox(width: Insets.s),
          ChoiceChip(label: Text(c.label), selected: _category == c, onSelected: (_) => setState(() => _category = c)),
        ],
        const SizedBox(width: Insets.s),
        FilterChip(
          avatar: const Icon(Icons.favorite, size: 18),
          label: Text('Обране (${state.favoriteProducts.length})'),
          selected: _onlyFavorites,
          onSelected: (v) => setState(() => _onlyFavorites = v),
        ),
      ]),
    );

    Widget content;
    if (state.isLoading && state.products.isEmpty) {
      content = _grid(6, (_) => const ProductCard.loading());
    } else if (state.error != null) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(Insets.xl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: Insets.m),
            Text(state.error!, textAlign: TextAlign.center),
            const SizedBox(height: Insets.m),
            CustomButton(text: 'Повторити', icon: const Icon(Icons.refresh), onPressed: state.loadProducts),
          ]),
        ),
      );
    } else {
      final list = state.products
          .where((p) => _category == null || p.category == _category)
          .where((p) => !_onlyFavorites || state.isFavorite(p))
          .toList();
      content = list.isEmpty
          ? const Center(child: Text('Тут поки порожньо. Проведіть пальцем по картці, щоб додати її в обране.'))
          : RefreshIndicator(
              onRefresh: state.loadProducts,
              child: _grid(list.length, (i) {
                final p = list[i];
                return ProductCard(
                  key: ValueKey(p.id),
                  product: p,
                  isFavorite: state.isFavorite(p),
                  inCart: state.quantityOf(p),
                  onFavoriteToggle: () => state.toggleFavorite(p),
                  onAddToCart: () => _add(p),
                );
              }),
            );
    }

    return Column(children: [
      filters,
      Expanded(child: AnimatedSwitcher(duration: AppDurations.normal, child: content)),
    ]);
  }

  /// Сітка з адаптивною кількістю колонок: картка не ширша за 340 dp.
  /// `GridView.builder` будує лише видимі картки (продуктивність).
  Widget _grid(int count, Widget Function(int) item) => GridView.builder(
        key: ValueKey('grid_$count${_category?.name}$_onlyFavorites'),
        padding: const EdgeInsets.fromLTRB(Insets.l, 0, Insets.l, Insets.l),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 340,
          mainAxisExtent: 330,
          crossAxisSpacing: Insets.m,
          mainAxisSpacing: Insets.m,
        ),
        itemCount: count,
        itemBuilder: (_, i) => item(i),
      );
}
