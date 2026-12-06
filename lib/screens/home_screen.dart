import 'package:flutter/material.dart';

import '../utils/app_scope.dart';
import '../utils/constants.dart';
import '../widgets/animated_counter.dart';
import '../widgets/custom_button.dart';
import '../widgets/profile_widget.dart';
import 'products_screen.dart';
import 'profile_screen.dart';
import 'showcase_screen.dart';

/// Головний екран з навігацією між розділами.
///
/// Адаптивність: до 900 dp — нижній [NavigationBar],
/// ширше — бічний [NavigationRail] (планшет, десктоп, web).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  static const _destinations = [
    (icon: Icons.dashboard_outlined, active: Icons.dashboard, label: 'Головна'),
    (icon: Icons.storefront_outlined, active: Icons.storefront, label: 'Товари'),
    (icon: Icons.person_outline, active: Icons.person, label: 'Профіль'),
    (icon: Icons.widgets_outlined, active: Icons.widgets, label: 'Вітрина'),
  ];

  void _go(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= Breakpoints.expanded;

    final body = IndexedStack(index: _tab, children: [
      _Dashboard(onOpenCatalog: () => _go(1)),
      const ProductsScreen(),
      const ProfileScreen(),
      const ShowcaseScreen(),
    ]);

    return Scaffold(
      appBar: AppBar(
        title: Text('${AppStrings.appTitle} · ${_destinations[_tab].label}'),
        actions: [
          IconButton(
            tooltip: state.themeMode == ThemeMode.dark ? 'Світла тема' : 'Темна тема',
            onPressed: state.toggleTheme,
            icon: Icon(state.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
          ),
          IconButton(
            key: const ValueKey('cart_button'),
            tooltip: 'Кошик: ${state.cartItemsCount}',
            onPressed: () => showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (_) => const _CartSheet()),
            icon: Badge.count(
              count: state.cartItemsCount,
              isLabelVisible: state.cartItemsCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          const SizedBox(width: Insets.s),
        ],
      ),
      body: wide
          ? Row(children: [
              NavigationRail(
                selectedIndex: _tab,
                onDestinationSelected: _go,
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final d in _destinations)
                    NavigationRailDestination(icon: Icon(d.icon), selectedIcon: Icon(d.active), label: Text(d.label)),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ])
          : body,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: _go,
              destinations: [
                for (final d in _destinations) NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.active), label: d.label),
              ],
            ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  final VoidCallback onOpenCatalog;
  const _Dashboard({required this.onOpenCatalog});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final text = Theme.of(context).textTheme;

    Widget stat(IconData icon, String label, String value) => Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(Insets.m),
              child: Column(children: [
                Icon(icon),
                const SizedBox(height: Insets.xs),
                Text(value, style: text.titleLarge),
                Text(label, style: text.bodySmall),
              ]),
            ),
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(Insets.l),
      children: [
        if (user != null) ProfileWidget(user: user, isCompact: true) else const LinearProgressIndicator(),
        const SizedBox(height: Insets.m),
        Row(children: [
          stat(Icons.favorite_outline, 'в обраному', '${state.favoriteProducts.length}'),
          const SizedBox(width: Insets.s),
          stat(Icons.shopping_cart_outlined, 'у кошику', '${state.cartItemsCount}'),
          const SizedBox(width: Insets.s),
          stat(Icons.inventory_2_outlined, 'товарів', state.isLoading ? '…' : '${state.products.length}'),
        ]),
        const SizedBox(height: Insets.m),
        const AnimatedCounter(label: 'Поїздки цього тижня (ціль — 7)', maxValue: 7, initialValue: 2),
        const SizedBox(height: Insets.m),
        CustomButton(
          text: 'Перейти до каталогу',
          icon: const Icon(Icons.storefront),
          expanded: true,
          onPressed: onOpenCatalog,
        ),
      ],
    );
  }
}

class _CartSheet extends StatelessWidget {
  const _CartSheet();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = state.products.where((p) => state.quantityOf(p) > 0).toList();
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.l, 0, Insets.l, Insets.l),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Кошик', style: text.titleLarge),
        const SizedBox(height: Insets.s),
        if (items.isEmpty) const Padding(padding: EdgeInsets.all(Insets.l), child: Text('Кошик порожній', textAlign: TextAlign.center)),
        for (final p in items)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(p.title),
            subtitle: Text('${state.quantityOf(p)} × ${p.priceLabel}'),
            trailing: IconButton(tooltip: 'Прибрати одну', onPressed: () => state.removeFromCart(p), icon: const Icon(Icons.remove_circle_outline)),
          ),
        const Divider(),
        Text('Разом: ${state.cartTotal.round()} грн', style: text.titleMedium, textAlign: TextAlign.end),
        const SizedBox(height: Insets.m),
        CustomButton(
          text: 'Очистити кошик',
          style: CustomButtonStyle.danger,
          icon: const Icon(Icons.delete_outline),
          onPressed: items.isEmpty ? null : state.clearCart,
        ),
      ]),
    );
  }
}
