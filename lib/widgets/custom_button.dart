import 'package:flutter/material.dart';

import '../utils/constants.dart';
import 'bouncy.dart';

/// Варіанти оформлення [CustomButton].
enum CustomButtonStyle {
  primary,
  secondary,
  danger,
  outline,
}

/// Універсальна кнопка дизайн-системи.
///
/// * кольори беруться з поточної теми ([ColorScheme] + [AppPalette]);
/// * `isLoading` блокує натискання й показує індикатор замість іконки;
/// * `onPressed == null` — кнопка вимкнена;
/// * натискання має «пружний» ефект ([Bouncy]).
///
/// ```dart
/// CustomButton(
///   text: 'У кошик',
///   icon: const Icon(Icons.add_shopping_cart),
///   style: CustomButtonStyle.primary,
///   isLoading: false,
///   onPressed: () => state.addToCart(product),
/// )
/// ```
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final CustomButtonStyle style;
  final Widget? icon;
  final bool isLoading;

  /// Розтягнути кнопку на всю доступну ширину.
  final bool expanded;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = CustomButtonStyle.primary,
    this.icon,
    this.isLoading = false,
    this.expanded = false,
  });

  bool get _enabled => onPressed != null && !isLoading;

  ({Color bg, Color fg, BorderSide side}) _colors(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return switch (style) {
      CustomButtonStyle.primary => (bg: scheme.primary, fg: scheme.onPrimary, side: BorderSide.none),
      CustomButtonStyle.secondary => (bg: scheme.secondaryContainer, fg: scheme.onSecondaryContainer, side: BorderSide.none),
      CustomButtonStyle.danger => (bg: scheme.error, fg: scheme.onError, side: BorderSide.none),
      CustomButtonStyle.outline => (bg: Colors.transparent, fg: scheme.primary, side: BorderSide(color: scheme.outline, width: 1.4)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors(context);
    final disabled = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38);
    final fg = _enabled || isLoading ? c.fg : disabled;
    final bg = _enabled || isLoading || style == CustomButtonStyle.outline
        ? c.bg
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12);

    final leading = isLoading
        ? SizedBox(
            key: const ValueKey('custom_button_loader'),
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        : icon;

    final content = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[
          IconTheme.merge(data: IconThemeData(color: fg, size: 20), child: leading),
          const SizedBox(width: Insets.s),
        ],
        Flexible(
          child: Text(
            text,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );

    return Semantics(
      // container: окремий вузол доступності, інакше кнопка «зливається»
      // з батьківською карткою і screen reader її не бачить.
      container: true,
      button: true,
      enabled: _enabled,
      label: isLoading ? '$text, триває завантаження' : text,
      excludeSemantics: true,
      child: Bouncy(
        enabled: _enabled,
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.s), side: c.side),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: _enabled ? onPressed : null,
            child: ConstrainedBox(
              // 48 dp — мінімальна зона дотику (рекомендація доступності).
              constraints: const BoxConstraints(minHeight: 48, minWidth: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Insets.l, vertical: Insets.s),
                child: Center(widthFactor: expanded ? null : 1, child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
