/// Користувач застосунку «ВелоМайстерня».
///
/// Модель незмінна (immutable): будь-яка зміна профілю створює новий
/// об'єкт через [copyWith], тому стан легко порівнювати й тестувати.
class User {
  final String id;
  final String name;
  final String email;
  final String role;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'Клієнт',
  });

  /// Ініціали для аватара: «Вадим Бойко» → «ВБ».
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  User copyWith({String? name, String? email, String? role}) => User(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        role: role ?? this.role,
      );

  /// Перевірка імені: повертає текст помилки або `null`, якщо все гаразд.
  static String? validateName(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Вкажіть ім\'я';
    if (v.length < 2) return 'Ім\'я занадто коротке';
    return null;
  }

  /// Перевірка email за простим шаблоном «щось@домен.зона».
  static String? validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Вкажіть email';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$').hasMatch(v)) {
      return 'Некоректний email';
    }
    return null;
  }

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        role: json['role'] as String? ?? 'Клієнт',
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'email': email, 'role': role};

  @override
  bool operator ==(Object other) =>
      other is User &&
      other.id == id &&
      other.name == name &&
      other.email == email &&
      other.role == role;

  @override
  int get hashCode => Object.hash(id, name, email, role);
}
