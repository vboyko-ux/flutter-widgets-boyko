/// Категорія товару веломайстерні.
enum ProductCategory {
  bikes('Велосипеди'),
  parts('Запчастини'),
  gear('Екіпірування');

  final String label;
  const ProductCategory(this.label);
}

/// Вид товару — за ним малюється ілюстрація (CustomPaint + іконка).
enum ProductKind { bike, tire, helmet, light, lock, bottle, gloves, chain, tools, backpack }

/// Товар каталогу. Незмінна модель; порівняння — за [id].
class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final ProductCategory category;
  final ProductKind kind;

  /// Залишок на складі. 0 — товар не можна додати в кошик.
  final int stock;
  final double rating;

  /// Основний колір ілюстрації у форматі 0xAARRGGBB.
  final int colorValue;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.kind,
    required this.stock,
    required this.rating,
    required this.colorValue,
  });

  bool get inStock => stock > 0;

  /// Ціна у форматі «1 250 грн».
  String get priceLabel {
    final whole = price.round().toString();
    final buf = StringBuffer();
    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) buf.write(' ');
      buf.write(whole[i]);
    }
    return '$buf грн';
  }

  /// Контракт API (див. docs/architecture.md, розділ «API contract»).
  factory Product.fromJson(Map<String, dynamic> json) {
    final price = (json['price'] as num).toDouble();
    if (price < 0) throw const FormatException('price < 0');
    return Product(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      price: price,
      category: ProductCategory.values.byName(json['category'] as String),
      kind: ProductKind.values.byName(json['kind'] as String),
      stock: json['stock'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      colorValue: int.parse((json['color'] as String).replaceFirst('#', 'FF'), radix: 16),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'price': price,
        'category': category.name,
        'kind': kind.name,
        'stock': stock,
        'rating': rating,
        'color': '#${(colorValue & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
      };

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Product($id, $title)';
}
