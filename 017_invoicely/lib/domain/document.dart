import 'package:invoicely/core/core.dart';

import 'money.dart';

class LineItem extends Equatable {
  const LineItem({
    required this.description,
    required this.quantity,
    required this.rate,
    this.taxable = true,
  });

  final String description;
  final double quantity;
  final double rate;
  final bool taxable;

  double get total => roundCents(quantity * rate);

  @override
  List<Object?> get props => [description, quantity, rate, taxable];
}

/// Amounts of an invoice or estimate. The discount applies before tax and is
/// spread evenly over taxable and untaxed lines.
class Totals extends Equatable {
  const Totals({
    required this.items,
    this.discountPercent = 0,
    this.taxPercent = 0,
  });

  final List<LineItem> items;
  final double discountPercent;
  final double taxPercent;

  double get subtotal => sumMoney(items.map((i) => i.total));

  double get discount => roundCents(subtotal * discountPercent / 100);

  double get tax {
    final taxable = sumMoney(items.where((i) => i.taxable).map((i) => i.total));
    return roundCents(taxable * (1 - discountPercent / 100) * taxPercent / 100);
  }

  double get total => roundCents(subtotal - discount + tax);

  @override
  List<Object?> get props => [items, discountPercent, taxPercent];
}

/// A service or product that can be dropped into any document.
class CatalogueItem extends Entity {
  const CatalogueItem({
    required this.id,
    required this.name,
    required this.rate,
    required this.unit,
    this.taxable = true,
  });

  @override
  final String id;
  final String name;
  final double rate;
  final String unit;
  final bool taxable;

  LineItem toLine() =>
      LineItem(description: name, quantity: 1, rate: rate, taxable: taxable);

  @override
  List<Object?> get props => [id, name, rate, unit, taxable];
}
