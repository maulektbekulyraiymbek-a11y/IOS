import 'package:intl/intl.dart';

enum ProductKind { service, equipment }

class Product {
  const Product(
    this.id,
    this.title,
    this.description,
    this.price,
    this.image, {
    this.name = '',
    this.city = '',
    this.years = 0,
    this.events = '',
    this.contact = '',
    this.rating,
    this.kind = ProductKind.service,
  });
  final int id, years;
  final String title, description, image, name, city, events, contact;
  final double price;
  final double? rating;
  final ProductKind kind;
  bool get isService => kind == ProductKind.service;
  String get formattedPrice => isService
      ? '${NumberFormat.decimalPattern("ru").format(price)} ₸'
      : '\$${price.toStringAsFixed(2)}';
  String get portrait => switch (id) {
    1001 => 'mc',
    1002 => 'photographer',
    1003 => 'mix',
    1004 => 'coordinator',
    1005 => 'film',
    1006 => 'phone',
    1007 => 'fashion',
    1008 => 'guest',
    1009 => 'sing',
    1010 => 'music',
    1011 => 'organizer',
    1012 => 'weddingman',
    _ => image,
  };
  String get experience {
    final suffix = years % 100 >= 11 && years % 100 <= 14
        ? 'лет'
        : switch (years % 10) {
            1 => 'год',
            2 || 3 || 4 => 'года',
            _ => 'лет',
          };
    return '$years $suffix';
  }

  bool matches(String query) {
    final words = query.toLowerCase().trim().split(RegExp(r'\s+'));
    final text =
        '$title $name $city $events $description ${image == 'dj' ? 'диджей ди-джей' : ''}'
            .toLowerCase();
    return words.every(text.contains);
  }

  factory Product.fromJson(Map<String, Object?> json) => Product(
    json['id'] as int,
    json['title'] as String,
    json['description'] as String,
    (json['price'] as num).toDouble(),
    json['thumbnail'] as String,
    rating: (json['rating'] as num?)?.toDouble(),
    kind: ProductKind.equipment,
  );
  factory Product.fromSavedJson(Map<String, Object?> j) => Product(
    j['id'] as int,
    j['title'] as String,
    j['description'] as String,
    (j['price'] as num).toDouble(),
    j['image'] as String,
    kind: ProductKind.values.byName(j['kind'] as String),
    name: j['name'] as String? ?? '',
    city: j['city'] as String? ?? '',
    years: j['years'] as int? ?? 0,
    events: j['events'] as String? ?? '',
    contact: j['contact'] as String? ?? '',
    rating: (j['rating'] as num?)?.toDouble(),
  );
  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'image': image,
    'price': price,
    'kind': kind.name,
    'rating': rating,
    'name': name,
    'city': city,
    'years': years,
    'events': events,
    'contact': contact,
  };
}
