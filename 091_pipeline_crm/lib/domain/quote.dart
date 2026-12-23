import 'package:pipeline_crm/core/core.dart';

/// Discounts above this need a manager.
const approvalThreshold = 15.0;

enum QuoteStatus {
  draft('Draft'),
  pending('Needs approval'),
  approved('Approved'),
  sent('Sent'),
  accepted('Accepted'),
  declined('Declined');

  const QuoteStatus(this.label);

  final String label;

  bool get isFinal => this == accepted || this == declined;
}

/// Sellable item of the price list.
class CatalogItem extends Entity {
  const CatalogItem({
    required this.id,
    required this.name,
    required this.unit,
    required this.priceCents,
    this.isActive = true,
  });

  @override
  final String id;
  final String name;

  /// Billing unit, for example `seat / year`.
  final String unit;
  final int priceCents;
  final bool isActive;

  CatalogItem withActive(bool isActive) => CatalogItem(
    id: id,
    name: name,
    unit: unit,
    priceCents: priceCents,
    isActive: isActive,
  );

  @override
  List<Object?> get props => [id, name, unit, priceCents, isActive];
}

/// Price is copied from the catalog so later price changes keep old quotes intact.
class QuoteLine extends Equatable {
  const QuoteLine({
    required this.itemId,
    required this.name,
    required this.unit,
    required this.priceCents,
    this.quantity = 1,
  });

  final String itemId;
  final String name;
  final String unit;
  final int priceCents;
  final int quantity;

  int get totalCents => priceCents * quantity;

  QuoteLine withQuantity(int quantity) => QuoteLine(
    itemId: itemId,
    name: name,
    unit: unit,
    priceCents: priceCents,
    quantity: quantity,
  );

  @override
  List<Object?> get props => [itemId, name, unit, priceCents, quantity];
}

class Quote extends Entity {
  const Quote({
    required this.id,
    required this.number,
    required this.dealId,
    required this.lines,
    required this.createdAt,
    required this.validUntil,
    this.discount = 0,
    this.tax = 0,
    this.status = QuoteStatus.draft,
  });

  @override
  final String id;
  final String number;
  final String dealId;
  final List<QuoteLine> lines;
  final DateTime createdAt;
  final DateTime validUntil;

  /// Percentages, 0 to 100.
  final double discount;
  final double tax;
  final QuoteStatus status;

  int get subtotalCents => lines.fold(0, (sum, line) => sum + line.totalCents);
  int get discountCents => (subtotalCents * discount / 100).round();
  int get netCents => subtotalCents - discountCents;
  int get taxCents => (netCents * tax / 100).round();
  int get totalCents => netCents + taxCents;

  bool get needsApproval => discount > approvalThreshold;
  bool get isEditable => status == QuoteStatus.draft;

  bool isExpired(DateTime now) =>
      !status.isFinal && validUntil.dateOnly.isBefore(now.dateOnly);

  /// Where the main action leads, or null when nothing can follow.
  /// Expired and empty quotes must be revised first.
  QuoteStatus? nextStatus(DateTime now, {required bool canApprove}) {
    if (lines.isEmpty || isExpired(now)) return null;
    return switch (status) {
      QuoteStatus.draft =>
        needsApproval && !canApprove
            ? QuoteStatus.pending
            : QuoteStatus.approved,
      QuoteStatus.pending => canApprove ? QuoteStatus.approved : null,
      QuoteStatus.approved => QuoteStatus.sent,
      QuoteStatus.sent => QuoteStatus.accepted,
      QuoteStatus.accepted || QuoteStatus.declined => null,
    };
  }

  Quote copyWith({
    List<QuoteLine>? lines,
    double? discount,
    double? tax,
    QuoteStatus? status,
    DateTime? validUntil,
  }) => Quote(
    id: id,
    number: number,
    dealId: dealId,
    lines: lines ?? this.lines,
    createdAt: createdAt,
    validUntil: validUntil ?? this.validUntil,
    discount: discount ?? this.discount,
    tax: tax ?? this.tax,
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => [
    id,
    number,
    dealId,
    lines,
    createdAt,
    validUntil,
    discount,
    tax,
    status,
  ];
}

/// Next number in the `Q-1001` sequence.
String nextQuoteNumber(Iterable<Quote> quotes) {
  final last = quotes.fold<int>(1000, (max, quote) {
    final value = int.tryParse(quote.number.replaceAll(RegExp(r'\D'), '')) ?? 0;
    return value > max ? value : max;
  });
  return 'Q-${last + 1}';
}
