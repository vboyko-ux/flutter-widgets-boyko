import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/product.dart';

/// Ілюстрація товару: фон малюється [ProductArtPainter] (CustomPaint),
/// зверху — іконка виду товару. Мережевих картинок немає, тому
/// застосунок працює офлайн і однаково виглядає на всіх платформах.
class ProductArt extends StatelessWidget {
  final Product product;
  final double iconSize;
  const ProductArt({super.key, required this.product, this.iconSize = 56});

  static const Map<ProductKind, IconData> icons = {
    ProductKind.bike: Icons.pedal_bike,
    ProductKind.tire: Icons.tire_repair,
    ProductKind.helmet: Icons.sports_motorsports,
    ProductKind.light: Icons.flashlight_on,
    ProductKind.lock: Icons.lock,
    ProductKind.bottle: Icons.local_drink,
    ProductKind.gloves: Icons.back_hand,
    ProductKind.chain: Icons.link,
    ProductKind.tools: Icons.build,
    ProductKind.backpack: Icons.backpack,
  };

  @override
  Widget build(BuildContext context) {
    final color = Color(product.colorValue);
    // RepaintBoundary: ілюстрація не перемальовується разом зі списком.
    return RepaintBoundary(
      child: CustomPaint(
        painter: ProductArtPainter(color: color, seed: product.id.codeUnits.fold(7, (a, b) => (a * 31 + b) & 0x7fffffff)),
        child: Center(
          child: Icon(
            icons[product.kind],
            size: iconSize,
            color: Colors.white,
            semanticLabel: product.title,
            shadows: const [Shadow(blurRadius: 12, color: Color(0x66000000), offset: Offset(0, 3))],
          ),
        ),
      ),
    );
  }
}

class ProductArtPainter extends CustomPainter {
  final Color color;
  final int seed;
  const ProductArtPainter({required this.color, required this.seed});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final hsl = HSLColor.fromColor(color);
    final darker = hsl.withLightness((hsl.lightness - 0.18).clamp(0.0, 1.0)).toColor();
    canvas.drawRect(
      rect,
      Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [color, darker]).createShader(rect),
    );

    final rnd = math.Random(seed);
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.18);
    // Кола-«колеса» різного розміру — у кожного товару свій візерунок.
    for (var i = 0; i < 4; i++) {
      final c = Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height);
      final r = size.shortestSide * (0.18 + rnd.nextDouble() * 0.35);
      ring.strokeWidth = 2 + rnd.nextDouble() * 6;
      canvas.drawCircle(c, r, ring);
    }
    // Діагональна «дорога».
    final road = Path()
      ..moveTo(0, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.5, size.height * (0.55 + rnd.nextDouble() * 0.2), size.width, size.height * 0.7)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(road, Paint()..color = Colors.black.withValues(alpha: 0.12));
  }

  @override
  bool shouldRepaint(covariant ProductArtPainter old) => old.color != color || old.seed != seed;
}
