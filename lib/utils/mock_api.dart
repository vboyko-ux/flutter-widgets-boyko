import '../models/product.dart';
import '../models/user.dart';

/// Контракт джерела даних. Реальний бекенд реалізує той самий інтерфейс
/// (GET /api/products → JSON-масив, GET /api/me → JSON-об'єкт).
abstract class ShopApi {
  Future<List<Product>> fetchProducts();
  Future<User> fetchCurrentUser();
}

/// Mock-реалізація: віддає JSON так, ніби він прийшов із мережі,
/// і розбирає його через [Product.fromJson] — так перевіряється контракт.
class MockShopApi implements ShopApi {
  final Duration latency;
  final bool failProducts;

  const MockShopApi({this.latency = const Duration(milliseconds: 1600), this.failProducts = false});

  @override
  Future<List<Product>> fetchProducts() async {
    await Future<void>.delayed(latency);
    if (failProducts) throw Exception('Сервер недоступний (503)');
    return mockProductsJson.map(Product.fromJson).toList(growable: false);
  }

  @override
  Future<User> fetchCurrentUser() async {
    await Future<void>.delayed(latency ~/ 4);
    return User.fromJson(mockUserJson);
  }
}

const Map<String, dynamic> mockUserJson = {
  'id': 'u-001',
  'name': 'Вадим Бойко',
  'email': 'v.boyko@istu.edu.ua',
  'role': 'Постійний клієнт',
};

const List<Map<String, dynamic>> mockProductsJson = [
  {'id': 'p-01', 'title': 'Міський велосипед «Дніпро 28»', 'description': 'Алюмінієва рама, 7 передач, багажник.', 'price': 14990, 'category': 'bikes', 'kind': 'bike', 'stock': 3, 'rating': 4.7, 'color': '#1E88E5'},
  {'id': 'p-02', 'title': 'Гірський велосипед «Карпати 29»', 'description': 'Гідравлічні гальма, вилка 100 мм.', 'price': 23400, 'category': 'bikes', 'kind': 'bike', 'stock': 1, 'rating': 4.9, 'color': '#43A047'},
  {'id': 'p-03', 'title': 'Покришка 29×2.2', 'description': 'Протектор для ґрунту й асфальту.', 'price': 890, 'category': 'parts', 'kind': 'tire', 'stock': 12, 'rating': 4.4, 'color': '#6D4C41'},
  {'id': 'p-04', 'title': 'Ланцюг 8 швидкостей', 'description': 'Нікельоване покриття, замок у комплекті.', 'price': 540, 'category': 'parts', 'kind': 'chain', 'stock': 0, 'rating': 4.2, 'color': '#546E7A'},
  {'id': 'p-05', 'title': 'Набір інструментів 16 в 1', 'description': 'Шестигранники, викрутки, вижимка ланцюга.', 'price': 760, 'category': 'parts', 'kind': 'tools', 'stock': 7, 'rating': 4.6, 'color': '#F4511E'},
  {'id': 'p-06', 'title': 'Шолом «Вітер»', 'description': '18 вентиляційних отворів, розмір M.', 'price': 1650, 'category': 'gear', 'kind': 'helmet', 'stock': 5, 'rating': 4.8, 'color': '#8E24AA'},
  {'id': 'p-07', 'title': 'Фара 800 лм', 'description': 'USB-C, 4 режими, до 6 годин.', 'price': 1190, 'category': 'gear', 'kind': 'light', 'stock': 9, 'rating': 4.5, 'color': '#FDD835'},
  {'id': 'p-08', 'title': 'U-замок із тросом', 'description': 'Загартована сталь, 2 ключі.', 'price': 980, 'category': 'gear', 'kind': 'lock', 'stock': 4, 'rating': 4.3, 'color': '#3949AB'},
  {'id': 'p-09', 'title': 'Фляга 750 мл', 'description': 'Харчовий пластик без BPA.', 'price': 260, 'category': 'gear', 'kind': 'bottle', 'stock': 20, 'rating': 4.1, 'color': '#00ACC1'},
  {'id': 'p-10', 'title': 'Рукавички без пальців', 'description': 'Гелеві вставки, розмір L.', 'price': 450, 'category': 'gear', 'kind': 'gloves', 'stock': 6, 'rating': 4.0, 'color': '#E53935'},
  {'id': 'p-11', 'title': 'Велорюкзак 18 л', 'description': 'Світловідбивні смуги, чохол від дощу.', 'price': 1340, 'category': 'gear', 'kind': 'backpack', 'stock': 2, 'rating': 4.6, 'color': '#00897B'},
];
