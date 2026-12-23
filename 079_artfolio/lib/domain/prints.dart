import 'package:artfolio/core/core.dart';

enum PrintSize {
  small('30 x 35 cm', 30, 3500, 2500),
  medium('50 x 59 cm', 50, 6500, 4500),
  large('70 x 82 cm', 70, 11000, 7000),
  wall('100 x 118 cm', 100, 18500, 12000);

  const PrintSize(this.label, this.widthCm, this.printCents, this.frameCents);

  final String label;
  final int widthCm;
  final int printCents;
  final int frameCents;
}

enum PrintPaper {
  matte('Matte', 100),
  cotton('Cotton rag', 130);

  const PrintPaper(this.label, this.percent);

  final String label;

  /// Price relative to matte.
  final int percent;
}

enum PrintFrame {
  none('No frame', 0xFFFFFFFF),
  black('Black', 0xFF1A1A1C),
  oak('Oak', 0xFFB98A56),
  white('White', 0xFFF4F2EE);

  const PrintFrame(this.label, this.color);

  final String label;
  final int color;
}

/// Itemised print price in cents.
class PrintQuote extends Equatable {
  factory PrintQuote({
    required PrintSize size,
    required PrintPaper paper,
    required PrintFrame frame,
    required int quantity,
  }) {
    final each =
        (size.printCents * paper.percent / 100).round() +
        (frame == PrintFrame.none ? 0 : size.frameCents);
    final items = each * quantity;
    final discount = quantity >= bulkFrom ? (items * 0.1).round() : 0;
    return PrintQuote._(
      eachCents: each,
      itemsCents: items,
      discountCents: discount,
      shippingCents: items - discount >= freeShippingFrom
          ? 0
          : shippingFlatCents,
    );
  }

  const PrintQuote._({
    required this.eachCents,
    required this.itemsCents,
    required this.discountCents,
    required this.shippingCents,
  });

  static const bulkFrom = 3;
  static const freeShippingFrom = 15000;
  static const shippingFlatCents = 1200;

  final int eachCents;
  final int itemsCents;
  final int discountCents;
  final int shippingCents;

  int get totalCents => itemsCents - discountCents + shippingCents;

  @override
  List<Object?> get props => [
    eachCents,
    itemsCents,
    discountCents,
    shippingCents,
  ];
}

enum OrderStage {
  received('Order received'),
  printing('Printing'),
  framing('Framing'),
  shipped('On its way'),
  delivered('Delivered');

  const OrderStage(this.label);

  final String label;
}

class PrintOrder extends Entity {
  const PrintOrder({
    required this.id,
    required this.artworkId,
    required this.size,
    required this.paper,
    required this.frame,
    required this.quantity,
    required this.totalCents,
    required this.placedAt,
    required this.recipient,
    required this.address,
    this.cancelledAt,
  });

  @override
  final String id;
  final String artworkId;
  final PrintSize size;
  final PrintPaper paper;
  final PrintFrame frame;
  final int quantity;
  final int totalCents;
  final DateTime placedAt;
  final String recipient;
  final String address;
  final DateTime? cancelledAt;

  bool get isCancelled => cancelledAt != null;

  String get number {
    final tail = id.toUpperCase().padLeft(6, '0');
    return 'AF-${tail.substring(tail.length - 6)}';
  }

  /// Production stages with the time each begins. Unframed prints skip framing
  /// and arrive a day sooner.
  List<({OrderStage stage, DateTime at})> get timeline {
    final extra = frame == PrintFrame.none ? 0 : 24;
    return [
      for (final (stage, hours) in [
        (OrderStage.received, 0),
        (OrderStage.printing, 12),
        if (extra > 0) (OrderStage.framing, 48),
        (OrderStage.shipped, 48 + extra),
        (OrderStage.delivered, 120 + extra),
      ])
        (stage: stage, at: placedAt.add(Duration(hours: hours))),
    ];
  }

  OrderStage stageAt(DateTime now) => timeline
      .lastWhere((s) => !s.at.isAfter(now), orElse: () => timeline.first)
      .stage;

  /// Orders can be cancelled until printing starts.
  bool canCancel(DateTime now) =>
      !isCancelled && stageAt(now) == OrderStage.received;

  PrintOrder cancel(DateTime now) => PrintOrder(
    id: id,
    artworkId: artworkId,
    size: size,
    paper: paper,
    frame: frame,
    quantity: quantity,
    totalCents: totalCents,
    placedAt: placedAt,
    recipient: recipient,
    address: address,
    cancelledAt: now,
  );

  @override
  List<Object?> get props => [id, artworkId, quantity, totalCents, cancelledAt];
}
