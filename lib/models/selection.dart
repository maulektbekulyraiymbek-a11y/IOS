import 'package:intl/intl.dart';

import 'product.dart';

enum CatalogOrder { recommended, rating, lowPrice, experience }

class Selection {
  const Selection({
    this.role,
    this.city,
    this.limit,
    this.event,
    this.order = CatalogOrder.recommended,
  });
  final String? role, city, event;
  final int? limit;
  final CatalogOrder order;
  bool get equipment => role == 'Оборудование';
  int get filterCount => [city, limit, event].whereType<Object>().length;
  Selection withRole(String? next) => next == 'Оборудование'
      ? const Selection(role: 'Оборудование')
      : Selection(
          role: next,
          city: city,
          event: event,
          limit: limit,
          order: order,
        );
  Selection withCity(String? next) => Selection(
    role: equipment ? null : role,
    city: next,
    event: event,
    limit: limit,
    order: order,
  );
  Selection withOrder(CatalogOrder value) => Selection(
    role: role,
    city: city,
    event: event,
    limit: limit,
    order: value,
  );
  List<Product> apply(Iterable<Product> items, String query) {
    final results = items.where((p) {
      if (equipment) return !p.isService && p.matches(query);
      return p.isService &&
          (role == null || p.title == role) &&
          (city == null || city!.toLowerCase() == p.city.toLowerCase()) &&
          (limit == null || p.price <= limit!) &&
          (event == null ||
              p.events.toLowerCase().contains(event!.toLowerCase())) &&
          p.matches(query);
    }).toList();
    switch (order) {
      case CatalogOrder.recommended:
        break;
      case CatalogOrder.rating:
        results.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
      case CatalogOrder.lowPrice:
        results.sort((a, b) => a.price.compareTo(b.price));
      case CatalogOrder.experience:
        results.sort((a, b) => b.years.compareTo(a.years));
    }
    return results;
  }
}

String tenge(num amount) =>
    '${NumberFormat.decimalPattern("ru").format(amount)} ₸';

class Estimate {
  Estimate(this.chosen);
  final List<Product> chosen;
  double get people =>
      chosen.where((p) => p.isService).fold(0.0, (sum, p) => sum + p.price);
  double get gear =>
      chosen.where((p) => !p.isService).fold(0.0, (sum, p) => sum + p.price);
  String get total => [
    if (chosen.any((p) => p.isService)) tenge(people),
    if (chosen.any((p) => !p.isService)) '\$${gear.toStringAsFixed(2)}',
  ].join(' + ');
  String get summary => [
    'Подборка Evently',
    for (final p in chosen)
      '${p.isService ? "${p.name}, ${p.title}" : p.title} — ${p.formattedPrice}',
    'Ориентировочно $total',
  ].join('\n');
}
