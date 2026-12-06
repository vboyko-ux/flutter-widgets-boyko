import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// «Пружний» ефект натискання для будь-якої кнопки.
///
/// [Listener] не перехоплює жести, тож дочірня кнопка працює як завжди,
/// а ми лише стискаємо її на pointer-down і відпускаємо з elasticOut.
///
/// ```dart
/// Bouncy(child: IconButton(onPressed: ..., icon: Icon(Icons.add)))
/// ```
class Bouncy extends StatefulWidget {
  final Widget child;
  final bool enabled;
  final double pressedScale;

  const Bouncy({super.key, required this.child, this.enabled = true, this.pressedScale = 0.9});

  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.fast,
    reverseDuration: AppDurations.slow,
  );
  late final Animation<double> _scale = Tween<double>(begin: 1, end: widget.pressedScale).animate(
    CurvedAnimation(parent: _controller, curve: Curves.easeOut, reverseCurve: Curves.elasticIn),
  );

  void _down(PointerDownEvent _) {
    if (widget.enabled) _controller.forward();
  }

  void _up(PointerEvent _) {
    if (_controller.value > 0) _controller.reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}
