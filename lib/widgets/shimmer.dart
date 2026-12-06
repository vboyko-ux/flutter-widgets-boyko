import 'package:flutter/material.dart';

import '../utils/constants.dart';
import '../utils/themes.dart';

/// Shimmer-ефект «завантаження» без сторонніх пакетів.
///
/// Один [AnimationController] у режимі repeat зсуває лінійний градієнт
/// через [GradientTransform], а [ShaderMask] накладає його на дочірні
/// сірі «кістки» (див. [ShimmerBox]).
class Shimmer extends StatefulWidget {
  final Widget child;
  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: AppDurations.shimmer)..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          colors: [palette.shimmerBase, palette.shimmerHighlight, palette.shimmerBase],
          stops: const [0.25, 0.5, 0.75],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          transform: _SlideGradient(_controller.value),
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

class _SlideGradient extends GradientTransform {
  final double t;
  const _SlideGradient(this.t);

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (t * 2 - 1), 0, 0);
}

/// Сірий прямокутник-«кістка» для скелетона.
class ShimmerBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  const ShimmerBox({super.key, this.width, required this.height, this.radius = Radii.s});

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: AppPalette.of(context).shimmerBase, borderRadius: BorderRadius.circular(radius)),
      );
}
