import 'package:flutter/material.dart';

import '../models/user.dart';
import '../utils/app_scope.dart';
import '../utils/constants.dart';
import '../utils/themes.dart';
import '../widgets/animated_counter.dart';
import '../widgets/custom_button.dart';
import '../widgets/product_card.dart';
import '../widgets/profile_widget.dart';

/// Вітрина компонентів (component library demo): усі варіанти віджетів
/// з інтерактивними перемикачами, палітра й типографіка дизайн-системи.
class ShowcaseScreen extends StatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  State<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends State<ShowcaseScreen> {
  // CustomButton
  CustomButtonStyle _style = CustomButtonStyle.primary;
  bool _loading = false;
  bool _withIcon = true;
  bool _enabled = true;
  int _taps = 0;
  // ProfileWidget
  bool _compact = false;
  double _profileWidth = 360;
  // AnimatedCounter
  double _max = 10;
  double _durationMs = 300;
  Color? _counterColor;
  // ProductCard
  bool _cardLoading = false;

  static const _demoUser = User(id: 'demo', name: 'Олена Коваль', email: 'olena.koval@example.com', role: 'Майстер');

  Widget _section(String title, String code, List<Widget> children) {
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: Insets.l),
      child: Padding(
        padding: const EdgeInsets.all(Insets.l),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: text.titleLarge),
          const SizedBox(height: Insets.s),
          ...children,
          const SizedBox(height: Insets.s),
          // Приклад коду — той самий, що в коментарях віджета.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Insets.m),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(Radii.s),
            ),
            child: SelectableText(code, style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final sample = state.products.isEmpty ? null : state.products.first;

    return ListView(
      padding: const EdgeInsets.all(Insets.l),
      children: [
        // ---------------- CustomButton ----------------
        _section(
          'CustomButton',
          "CustomButton(\n  text: 'Натисни',\n  style: CustomButtonStyle.${_style.name},\n  icon: ${_withIcon ? "const Icon(Icons.bolt)" : "null"},\n  isLoading: $_loading,\n  onPressed: ${_enabled ? "() {}" : "null"},\n)",
          [
            SegmentedButton<CustomButtonStyle>(
              segments: [for (final s in CustomButtonStyle.values) ButtonSegment(value: s, label: Text(s.name))],
              selected: {_style},
              onSelectionChanged: (v) => setState(() => _style = v.first),
              showSelectedIcon: false,
            ),
            Wrap(spacing: Insets.s, children: [
              FilterChip(label: const Text('isLoading'), selected: _loading, onSelected: (v) => setState(() => _loading = v)),
              FilterChip(label: const Text('icon'), selected: _withIcon, onSelected: (v) => setState(() => _withIcon = v)),
              FilterChip(label: const Text('enabled'), selected: _enabled, onSelected: (v) => setState(() => _enabled = v)),
            ]),
            const SizedBox(height: Insets.m),
            Row(children: [
              CustomButton(
                key: const ValueKey('showcase_button'),
                text: 'Натисни',
                style: _style,
                icon: _withIcon ? const Icon(Icons.bolt) : null,
                isLoading: _loading,
                onPressed: _enabled ? () => setState(() => _taps++) : null,
              ),
              const SizedBox(width: Insets.m),
              Text('натискань: $_taps'),
            ]),
            const SizedBox(height: Insets.m),
            Wrap(spacing: Insets.s, runSpacing: Insets.s, children: [
              for (final s in CustomButtonStyle.values) CustomButton(text: s.name, style: s, onPressed: () {}),
              const CustomButton(text: 'disabled'),
            ]),
          ],
        ),

        // ---------------- ProfileWidget ----------------
        _section(
          'ProfileWidget',
          'ProfileWidget(\n  user: user,\n  isCompact: $_compact,\n  onEditPressed: () {},\n) // ширина контейнера: ${_profileWidth.round()} dp',
          [
            SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('isCompact'), value: _compact, onChanged: (v) => setState(() => _compact = v)),
            Text('Ширина контейнера: ${_profileWidth.round()} dp (від 600 — горизонтальний макет)'),
            Slider(min: 260, max: 720, divisions: 23, value: _profileWidth, label: '${_profileWidth.round()}', onChanged: (v) => setState(() => _profileWidth = v)),
            Align(
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: AppDurations.normal,
                width: _profileWidth,
                child: ProfileWidget(user: _demoUser, isCompact: _compact, onEditPressed: () {}),
              ),
            ),
          ],
        ),

        // ---------------- AnimatedCounter ----------------
        _section(
          'AnimatedCounter',
          'AnimatedCounter(\n  maxValue: ${_max.round()},\n  animationDuration: Duration(milliseconds: ${_durationMs.round()}),\n  primaryColor: ${_counterColor == null ? 'null' : 'Color(0x${_counterColor!.toARGB32().toRadixString(16).toUpperCase()})'},\n)',
          [
            Text('maxValue: ${_max.round()}'),
            Slider(min: 3, max: 30, divisions: 27, value: _max, onChanged: (v) => setState(() => _max = v)),
            Text('animationDuration: ${_durationMs.round()} мс'),
            Slider(min: 100, max: 1200, divisions: 11, value: _durationMs, onChanged: (v) => setState(() => _durationMs = v)),
            Wrap(spacing: Insets.s, children: [
              for (final c in const [null, Color(0xFF1E88E5), Color(0xFF8E24AA), Color(0xFFF4511E)])
                ChoiceChip(
                  avatar: CircleAvatar(backgroundColor: c ?? Theme.of(context).colorScheme.primary),
                  label: Text(c == null ? 'з теми' : '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).toUpperCase()}'),
                  selected: _counterColor == c,
                  onSelected: (_) => setState(() => _counterColor = c),
                ),
            ]),
            const SizedBox(height: Insets.m),
            Center(
              child: SizedBox(
                width: 320,
                child: AnimatedCounter(
                  maxValue: _max.round(),
                  animationDuration: Duration(milliseconds: _durationMs.round()),
                  primaryColor: _counterColor,
                  label: 'Демо-лічильник',
                ),
              ),
            ),
          ],
        ),

        // ---------------- ProductCard ----------------
        _section(
          'ProductCard',
          _cardLoading ? 'const ProductCard.loading()' : 'ProductCard(\n  product: product,\n  isFavorite: state.isFavorite(product),\n  onFavoriteToggle: ..., onAddToCart: ...,\n)',
          [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Стан завантаження (shimmer)'),
              value: _cardLoading,
              onChanged: (v) => setState(() => _cardLoading = v),
            ),
            Center(
              child: SizedBox(
                width: 300,
                height: 330,
                child: _cardLoading || sample == null
                    ? const ProductCard.loading()
                    : ProductCard(
                        product: sample,
                        isFavorite: state.isFavorite(sample),
                        inCart: state.quantityOf(sample),
                        onFavoriteToggle: () => state.toggleFavorite(sample),
                        onAddToCart: () => state.addToCart(sample),
                      ),
              ),
            ),
          ],
        ),

        // ---------------- Design tokens ----------------
        _section('Палітра і типографіка', 'Theme.of(context).colorScheme / AppPalette.of(context)', [const _Palette()]),
      ],
    );
  }
}

class _Palette extends StatelessWidget {
  const _Palette();

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final p = AppPalette.of(context);
    final t = Theme.of(context).textTheme;
    final swatches = <(String, Color)>[
      ('primary', s.primary),
      ('secondary', s.secondary),
      ('tertiary', s.tertiary),
      ('error', s.error),
      ('surface', s.surfaceContainerLow),
      ('success', p.success),
      ('favorite', p.favorite),
      ('shimmer', p.shimmerBase),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: Insets.s, runSpacing: Insets.s, children: [
        for (final (name, c) in swatches)
          Column(children: [
            Container(
              width: 64,
              height: 40,
              decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(Radii.s), border: Border.all(color: s.outlineVariant)),
            ),
            Text(name, style: t.labelSmall),
            Text('#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}', style: t.labelSmall),
          ]),
      ]),
      const SizedBox(height: Insets.m),
      Text('titleLarge — заголовок екрана', style: t.titleLarge),
      Text('titleMedium — назва товару', style: t.titleMedium),
      Text('bodyMedium — основний текст', style: t.bodyMedium),
      Text('bodySmall — підписи', style: t.bodySmall),
    ]);
  }
}
