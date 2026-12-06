import 'package:flutter/material.dart';

import '../models/user.dart';
import '../utils/constants.dart';
import '../utils/themes.dart';
import 'custom_button.dart';

/// Профіль користувача: аватар з ініціалами, ім'я, email, роль.
///
/// * `isCompact: true` — один рядок (для шапки, списків);
/// * розгорнутий режим сам підлаштовується під ширину ([LayoutBuilder]):
///   вузько — вертикально, від 600 dp — горизонтально;
/// * кольори й градієнт шапки — з теми ([AppPalette]).
///
/// ```dart
/// ProfileWidget(user: user, isCompact: false, onEditPressed: _edit)
/// ```
class ProfileWidget extends StatelessWidget {
  final User user;
  final VoidCallback? onEditPressed;
  final bool isCompact;

  const ProfileWidget({
    super.key,
    required this.user,
    this.onEditPressed,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      // Дуже вузький контейнер завжди показуємо компактно.
      if (isCompact || constraints.maxWidth < Breakpoints.compact - 60) {
        return _Compact(user: user, onEditPressed: onEditPressed);
      }
      return _Expanded(user: user, onEditPressed: onEditPressed, wide: constraints.maxWidth >= Breakpoints.medium);
    });
  }
}

class _Avatar extends StatelessWidget {
  final User user;
  final double radius;
  const _Avatar({required this.user, required this.radius});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'Аватар ${user.name}',
      image: true,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(shape: BoxShape.circle, color: scheme.surface),
        child: CircleAvatar(
          radius: radius,
          backgroundColor: scheme.primaryContainer,
          child: Text(
            user.initials,
            style: TextStyle(fontSize: radius * 0.75, fontWeight: FontWeight.w700, color: scheme.onPrimaryContainer),
          ),
        ),
      ),
    );
  }
}

class _Compact extends StatelessWidget {
  final User user;
  final VoidCallback? onEditPressed;
  const _Compact({required this.user, this.onEditPressed});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      key: const ValueKey('profile_compact'),
      child: Padding(
        padding: const EdgeInsets.all(Insets.s),
        child: Row(children: [
          _Avatar(user: user, radius: 20),
          const SizedBox(width: Insets.m),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user.name, style: text.titleMedium, overflow: TextOverflow.ellipsis),
              Text(user.email, style: text.bodySmall, overflow: TextOverflow.ellipsis),
            ]),
          ),
          if (onEditPressed != null)
            IconButton(tooltip: 'Редагувати профіль', onPressed: onEditPressed, icon: const Icon(Icons.edit_outlined)),
        ]),
      ),
    );
  }
}

class _Expanded extends StatelessWidget {
  final User user;
  final VoidCallback? onEditPressed;
  final bool wide;
  const _Expanded({required this.user, this.onEditPressed, required this.wide});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final palette = AppPalette.of(context);

    final details = Column(
      crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(user.name, style: text.titleLarge, textAlign: TextAlign.center),
        const SizedBox(height: Insets.xs),
        Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.mail_outline, size: 16),
          const SizedBox(width: Insets.xs),
          Flexible(child: Text(user.email, style: text.bodyMedium, overflow: TextOverflow.ellipsis)),
        ]),
        const SizedBox(height: Insets.s),
        Chip(avatar: const Icon(Icons.verified_outlined, size: 18), label: Text(user.role), visualDensity: VisualDensity.compact),
        if (onEditPressed != null) ...[
          const SizedBox(height: Insets.s),
          CustomButton(
            text: 'Редагувати',
            icon: const Icon(Icons.edit_outlined),
            style: CustomButtonStyle.outline,
            onPressed: onEditPressed,
          ),
        ],
      ],
    );

    return Card(
      key: const ValueKey('profile_expanded'),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        Container(height: wide ? 56 : 64, decoration: BoxDecoration(gradient: palette.headerGradient)),
        Transform.translate(
          offset: const Offset(0, -36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Insets.l),
            child: wide
                ? Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    _Avatar(user: user, radius: 44),
                    const SizedBox(width: Insets.xl),
                    Expanded(child: Padding(padding: const EdgeInsets.only(top: 40), child: details)),
                  ])
                : Column(children: [_Avatar(user: user, radius: 40), const SizedBox(height: Insets.s), details]),
          ),
        ),
      ]),
    );
  }
}
