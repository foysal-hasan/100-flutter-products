import 'package:posly/core/core.dart';

import '../domain/item.dart';
import '../domain/sale.dart';
import '../domain/ticket.dart';

Ticket ticketFromJson(Json j) => Ticket(
  discountPercent: j['discountPercent'] as int,
  taxPercent: (j['taxPercent'] as num).toDouble(),
  customerId: j['customerId'] as String?,
  hasReward: j['hasReward'] as bool? ?? false,
  name: j['name'] as String? ?? '',
  lines: [
    for (final line in (j['lines'] as List<dynamic>).cast<Json>())
      TicketLine(
        itemId: line['itemId'] as String,
        name: line['name'] as String,
        priceCents: line['priceCents'] as int,
        quantity: line['quantity'] as int,
        note: line['note'] as String? ?? '',
        options: [
          for (final o
              in (line['options'] as List<dynamic>? ?? const []).cast<Json>())
            ItemOption(o['name'] as String, o['priceCents'] as int),
        ],
      ),
  ],
);

Json ticketToJson(Ticket t) => {
  'discountPercent': t.discountPercent,
  'taxPercent': t.taxPercent,
  'customerId': t.customerId,
  'hasReward': t.hasReward,
  'name': t.name,
  'lines': [
    for (final l in t.lines)
      {
        'itemId': l.itemId,
        'name': l.name,
        'priceCents': l.priceCents,
        'quantity': l.quantity,
        'note': l.note,
        'options': [
          for (final o in l.options)
            {'name': o.name, 'priceCents': o.priceCents},
        ],
      },
  ],
};

RestRepository<OpenTicket> openTicketRepository(ApiClient api) =>
    RestRepository<OpenTicket>(
      api: api,
      path: '/open_tickets',
      fromJson: (j) => OpenTicket(
        id: j['id'] as String,
        ticket: ticketFromJson(j['ticket'] as Json),
        openedAt: DateTime.parse(j['openedAt'] as String),
        staff: j['staff'] as String,
      ),
      toJson: (t) => {
        'id': t.id,
        'ticket': ticketToJson(t.ticket),
        'openedAt': t.openedAt.toIso8601String(),
        'staff': t.staff,
      },
    );

RestRepository<Sale> saleRepository(ApiClient api) => RestRepository<Sale>(
  api: api,
  path: '/sales',
  fromJson: (j) => Sale(
    id: j['id'] as String,
    number: j['number'] as int,
    ticket: ticketFromJson(j['ticket'] as Json),
    date: DateTime.parse(j['date'] as String),
    staff: j['staff'] as String,
    shiftId: j['shiftId'] as String,
    payments: [
      for (final p in (j['payments'] as List<dynamic>).cast<Json>())
        Payment(
          method: PaymentMethod.values.byName(p['method'] as String),
          cents: p['cents'] as int,
          tenderedCents: p['tenderedCents'] as int?,
          tipCents: p['tipCents'] as int? ?? 0,
        ),
    ],
    refunds: [
      for (final r in (j['refunds'] as List<dynamic>? ?? const []).cast<Json>())
        Refund(
          units: (r['units'] as Json).cast<String, int>(),
          cents: r['cents'] as int,
          method: PaymentMethod.values.byName(r['method'] as String),
          reason: r['reason'] as String,
          staff: r['staff'] as String,
          at: DateTime.parse(r['at'] as String),
        ),
    ],
  ),
  toJson: (s) => {
    'id': s.id,
    'number': s.number,
    'ticket': ticketToJson(s.ticket),
    'date': s.date.toIso8601String(),
    'staff': s.staff,
    'shiftId': s.shiftId,
    'payments': [
      for (final p in s.payments)
        {
          'method': p.method.name,
          'cents': p.cents,
          'tenderedCents': p.tenderedCents,
          'tipCents': p.tipCents,
        },
    ],
    'refunds': [
      for (final r in s.refunds)
        {
          'units': r.units,
          'cents': r.cents,
          'method': r.method.name,
          'reason': r.reason,
          'staff': r.staff,
          'at': r.at.toIso8601String(),
        },
    ],
  },
);
