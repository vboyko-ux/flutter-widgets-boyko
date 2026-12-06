import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../utils/constants.dart';
import '../utils/themes.dart';
import 'bouncy.dart';

/// Анімований лічильник із прогресом до [maxValue].
///
/// Анімації:
/// 1. scale — число «підстрибує» при кожній зміні (`_scaleController`);
/// 2. color transition — при досягненні максимуму колір плавно стає
///    кольором успіху (`_colorController` + [ColorTween]);
/// 3. bounce — кнопки «−», «+», «скинути» обгорнуті в [Bouncy];
/// 4. progress — кільце (CustomPaint) і лінійна смуга плавно доїжджають
///    до нового значення ([TweenAnimationBuilder]).
///
/// Життєвий цикл: контролери створюються в `initState`, тривалість
/// оновлюється в `didUpdateWidget`, звільняються в `dispose`.
class AnimatedCounter extends StatefulWidget {
  final int initialValue;
  final int maxValue;
  final Duration animationDuration;
  final Color? primaryColor;
  final String label;
  final ValueChanged<int>? onChanged;

  const AnimatedCounter({
    super.key,
    this.initialValue = 0,
    this.maxValue = 100,
    this.animationDuration = const Duration(milliseconds: 300),
    this.primaryColor,
    this.label = 'Лічильник',
    this.onChanged,
  }) : assert(maxValue > 0, 'maxValue має бути > 0');

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter> with TickerProviderStateMixin {
  late AnimationController _controller; // scale «підстрибування»
  late Animation<double> _animation;
  late AnimationController _colorController; // перехід кольору на максимумі
  late int _value;

  bool get _atMax => _value >= widget.maxValue;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue.clamp(0, widget.maxValue);
    _controller = AnimationController(vsync: this, duration: widget.animationDuration);
    _animation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35).chain(CurveTween(curve: Curves.easeOut)), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0).chain(CurveTween(curve: Curves.elasticOut)), weight: 60),
    ]).animate(_controller);
    _colorController = AnimationController(vsync: this, duration: widget.animationDuration * 2, value: _atMax ? 1 : 0);
  }

  @override
  void didUpdateWidget(covariant AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationDuration != widget.animationDuration) {
      _controller.duration = widget.animationDuration;
      _colorController.duration = widget.animationDuration * 2;
    }
    if (oldWidget.maxValue != widget.maxValue) {
      _value = _value.clamp(0, widget.maxValue);
      _syncColor();
    }
  }

  void _set(int next) {
    final clamped = next.clamp(0, widget.maxValue);
    if (clamped == _value) return;
    setState(() => _value = clamped);
    _controller.forward(from: 0);
    _syncColor();
    widget.onChanged?.call(_value);
  }

  void _syncColor() => _atMax ? _colorController.forward() : _colorController.reverse();

  @override
  void dispose() {
    _controller.dispose();
    _colorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = AppPalette.of(context);
    final base = widget.primaryColor ?? scheme.primary;
    final color = ColorTween(begin: base, end: palette.success).animate(
      CurvedAnimation(parent: _colorController, curve: Curves.easeInOut),
    );
    final text = Theme.of(context).textTheme;

    return AnimatedBuilder(
      animation: color,
      builder: (context, _) {
        final c = color.value ?? base;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(Insets.l),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(widget.label, style: text.titleMedium),
              const SizedBox(height: Insets.m),
              SizedBox(
                width: 150,
                height: 150,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: _value / widget.maxValue),
                  duration: widget.animationDuration * 2,
                  curve: Curves.easeOutCubic,
                  builder: (context, progress, child) => CustomPaint(
                    painter: RingPainter(progress: progress, color: c, track: scheme.surfaceContainerHighest),
                    child: child,
                  ),
                  child: Center(
                    child: ScaleTransition(
                      scale: _animation,
                      child: Semantics(
                        liveRegion: true,
                        label: '${widget.label}: $_value з ${widget.maxValue}',
                        child: Text(
                          '$_value',
                          key: const ValueKey('counter_value'),
                          style: text.displaySmall?.copyWith(color: c, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Insets.m),
              TweenAnimationBuilder<double>(
                tween: Tween(end: _value / widget.maxValue),
                duration: widget.animationDuration * 2,
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.s),
                  child: LinearProgressIndicator(value: v, minHeight: 8, color: c, backgroundColor: scheme.surfaceContainerHighest),
                ),
              ),
              const SizedBox(height: Insets.xs),
              AnimatedSwitcher(
                duration: AppDurations.normal,
                child: Text(
                  _atMax ? 'Ціль досягнуто!' : 'до цілі: ${widget.maxValue - _value}',
                  key: ValueKey(_atMax),
                  style: text.bodySmall?.copyWith(color: _atMax ? c : null, fontWeight: _atMax ? FontWeight.w700 : null),
                ),
              ),
              const SizedBox(height: Insets.s),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Bouncy(
                  enabled: _value > 0,
                  child: IconButton.filledTonal(
                    tooltip: 'Зменшити',
                    onPressed: _value > 0 ? () => _set(_value - 1) : null,
                    icon: const Icon(Icons.remove),
                  ),
                ),
                const SizedBox(width: Insets.m),
                Bouncy(
                  enabled: !_atMax,
                  child: IconButton.filled(
                    tooltip: 'Збільшити',
                    style: IconButton.styleFrom(backgroundColor: c),
                    onPressed: _atMax ? null : () => _set(_value + 1),
                    icon: const Icon(Icons.add),
                  ),
                ),
                const SizedBox(width: Insets.m),
                Bouncy(
                  child: IconButton.outlined(
                    tooltip: 'Скинути',
                    onPressed: _value == 0 ? null : () => _set(0),
                    icon: const Icon(Icons.restart_alt),
                  ),
                ),
              ]),
            ]),
          ),
        );
      },
    );
  }
}

/// Кільцевий індикатор прогресу, намальований вручну (CustomPainter).
class RingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color track;

  const RingPainter({required this.progress, required this.color, required this.track});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 12.0;
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(r, 0, math.pi * 2, false, trackPaint);

    if (progress <= 0) return;
    final sweep = math.pi * 2 * progress.clamp(0.0, 1.0);
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: sweep,
        colors: [color.withValues(alpha: 0.45), color],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);
    canvas.drawArc(r, -math.pi / 2, sweep, false, arcPaint);

    // «Голівка» прогресу — світла точка на кінці дуги.
    final angle = -math.pi / 2 + sweep;
    final head = r.center + Offset(math.cos(angle), math.sin(angle)) * (r.width / 2);
    canvas.drawCircle(head, stroke / 3, Paint()..color = Colors.white.withValues(alpha: 0.9));
  }

  @override
  bool shouldRepaint(covariant RingPainter old) =>
      old.progress != progress || old.color != color || old.track != track;
}
