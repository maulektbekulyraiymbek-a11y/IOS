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
  bool matches(String query) => '$title $name $city $events $description'
      .toLowerCase()
      .contains(query.trim().toLowerCase());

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
