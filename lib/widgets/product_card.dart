import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/constants.dart';
import '../utils/themes.dart';
import 'bouncy.dart';
import 'custom_button.dart';
import 'product_art.dart';
import 'shimmer.dart';

/// Інтерактивна картка товару.
///
/// * swipe вліво/вправо — додати в обране або прибрати ([Dismissible],
///   який не видаляє картку, а лише викликає [onFavoriteToggle]);
/// * серце «вибухає» анімацією при зміні стану (`didUpdateWidget`);
/// * натискання на ілюстрацію — Hero-перехід і zoom ([InteractiveViewer]);
/// * [ProductCard.loading] — скелетон із shimmer-ефектом.
///
/// ```dart
/// ProductCard(
///   product: p,
///   isFavorite: state.isFavorite(p),
///   inCart: state.quantityOf(p),
///   onFavoriteToggle: () => state.toggleFavorite(p),
///   onAddToCart: () => state.addToCart(p),
/// )
/// ```
class ProductCard extends StatefulWidget {
  final Product? product;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onAddToCart;
  final bool isFavorite;
  final int inCart;

  const ProductCard({
    super.key,
    required Product this.product,
    this.onFavoriteToggle,
    this.onAddToCart,
    this.isFavorite = false,
    this.inCart = 0,
  });

  /// Скелетон картки на час завантаження.
  const ProductCard.loading({super.key})
      : product = null,
        onFavoriteToggle = null,
        onAddToCart = null,
        isFavorite = false,
        inCart = 0;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> with SingleTickerProviderStateMixin {
  late final AnimationController _heart = AnimationController(vsync: this, duration: AppDurations.slow);
  late final Animation<double> _heartScale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.6), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.6, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 65),
  ]).animate(_heart);

  @override
  void didUpdateWidget(covariant ProductCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isFavorite != widget.isFavorite) _heart.forward(from: 0);
  }

  @override
  void dispose() {
    _heart.dispose();
    super.dispose();
  }

  void _openZoom(Product p) {
    Navigator.of(context).push(PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Colors.black87,
      barrierDismissible: true,
      transitionDuration: AppDurations.normal,
      pageBuilder: (context, animation, _) => FadeTransition(opacity: animation, child: _ZoomView(product: p)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    if (p == null) return const _SkeletonCard();

    final palette = AppPalette.of(context);
    final text = Theme.of(context).textTheme;

    Widget swipeBg(Alignment a) => Container(
          alignment: a,
          padding: const EdgeInsets.symmetric(horizontal: Insets.xl),
          decoration: BoxDecoration(color: palette.favorite.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(Radii.m)),
          child: Icon(widget.isFavorite ? Icons.heart_broken : Icons.favorite, color: palette.favorite, size: 32),
        );

    return Dismissible(
      key: ValueKey('swipe_${p.id}'),
      background: swipeBg(Alignment.centerLeft),
      secondaryBackground: swipeBg(Alignment.centerRight),
      dismissThresholds: const {DismissDirection.startToEnd: 0.3, DismissDirection.endToStart: 0.3},
      // Картку не видаляємо: лише перемикаємо «обране» і повертаємо її на місце.
      confirmDismiss: (_) async {
        widget.onFavoriteToggle?.call();
        return false;
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: Stack(fit: StackFit.expand, children: [
              GestureDetector(
                key: ValueKey('art_${p.id}'),
                onTap: () => _openZoom(p),
                child: Hero(tag: 'art_${p.id}', child: ProductArt(product: p)),
              ),
              Positioned(
                top: Insets.xs,
                right: Insets.xs,
                child: Bouncy(
                  child: IconButton(
                    key: ValueKey('fav_${p.id}'),
                    tooltip: widget.isFavorite ? 'Прибрати з обраного' : 'Додати в обране',
                    style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.85)),
                    onPressed: widget.onFavoriteToggle,
                    icon: ScaleTransition(
                      scale: _heartScale,
                      child: Icon(widget.isFavorite ? Icons.favorite : Icons.favorite_border, color: palette.favorite),
                    ),
                  ),
                ),
              ),
              if (!p.inStock)
                Positioned(
                  left: Insets.s,
                  bottom: Insets.s,
                  child: Chip(label: const Text('Немає в наявності'), visualDensity: VisualDensity.compact, backgroundColor: Theme.of(context).colorScheme.errorContainer),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.m, Insets.s, Insets.m, Insets.m),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.title, style: text.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(p.description, style: text.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: Insets.xs),
              Row(children: [
                Expanded(child: Text(p.priceLabel, overflow: TextOverflow.ellipsis, style: text.titleMedium?.copyWith(color: Theme.of(context).colorScheme.primary))),
                const Icon(Icons.star_rounded, size: 18, color: Color(0xFFFFB300)),
                Text(p.rating.toStringAsFixed(1), style: text.bodySmall),
              ]),
              const SizedBox(height: Insets.s),
              CustomButton(
                key: ValueKey('add_${p.id}'),
                text: widget.inCart > 0 ? 'У кошику: ${widget.inCart}' : 'У кошик',
                icon: Icon(widget.inCart > 0 ? Icons.shopping_cart : Icons.add_shopping_cart),
                style: widget.inCart > 0 ? CustomButtonStyle.secondary : CustomButtonStyle.primary,
                expanded: true,
                onPressed: p.inStock ? widget.onAddToCart : null,
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _ZoomView extends StatelessWidget {
  final Product product;
  const _ZoomView({required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(children: [
          Center(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: AspectRatio(
                aspectRatio: 1,
                child: Padding(
                  padding: const EdgeInsets.all(Insets.xl),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.l),
                    child: Hero(tag: 'art_${product.id}', child: ProductArt(product: product, iconSize: 140)),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: Insets.l,
            right: Insets.l,
            bottom: Insets.l,
            child: Text(
              '${product.title}\nЗведіть пальці або прокрутіть коліщатко, щоб наблизити',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ),
          Positioned(
            top: Insets.s,
            right: Insets.s,
            child: IconButton.filledTonal(tooltip: 'Закрити', onPressed: () => Navigator.of(context).pop(), icon: const Icon(Icons.close)),
          ),
        ]),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Завантаження товару',
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Shimmer(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: const [
            Expanded(child: ShimmerBox(height: double.infinity, radius: 0)),
            Padding(
              padding: EdgeInsets.all(Insets.m),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ShimmerBox(width: 180, height: 16),
                SizedBox(height: Insets.s),
                ShimmerBox(width: 120, height: 12),
                SizedBox(height: Insets.m),
                ShimmerBox(height: 44),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
