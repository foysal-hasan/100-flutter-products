import 'package:pipeline_crm/core/core.dart';

import '../domain/quote.dart';

RestRepository<CatalogItem> catalogRepository(ApiClient api) =>
    RestRepository<CatalogItem>(
      api: api,
      path: '/catalog',
      fromJson: (j) => CatalogItem(
        id: j['id'] as String,
        name: j['name'] as String,
        unit: j['unit'] as String,
        priceCents: j['priceCents'] as int,
        isActive: j['isActive'] as bool? ?? true,
      ),
      toJson: (i) => {
        'id': i.id,
        'name': i.name,
        'unit': i.unit,
        'priceCents': i.priceCents,
        'isActive': i.isActive,
      },
    );

RestRepository<Quote> quoteRepository(ApiClient api) => RestRepository<Quote>(
  api: api,
  path: '/quotes',
  fromJson: (j) => Quote(
    id: j['id'] as String,
    number: j['number'] as String,
    dealId: j['dealId'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
    validUntil: DateTime.parse(j['validUntil'] as String),
    discount: (j['discount'] as num).toDouble(),
    tax: (j['tax'] as num).toDouble(),
    status: QuoteStatus.values.byName(j['status'] as String),
    lines: [
      for (final line in (j['lines'] as List<dynamic>).cast<Json>())
        QuoteLine(
          itemId: line['itemId'] as String,
          name: line['name'] as String,
          unit: line['unit'] as String,
          priceCents: line['priceCents'] as int,
          quantity: line['quantity'] as int,
        ),
    ],
  ),
  toJson: (q) => {
    'id': q.id,
    'number': q.number,
    'dealId': q.dealId,
    'createdAt': q.createdAt.toIso8601String(),
    'validUntil': q.validUntil.toIso8601String(),
    'discount': q.discount,
    'tax': q.tax,
    'status': q.status.name,
    'lines': [
      for (final line in q.lines)
        {
          'itemId': line.itemId,
          'name': line.name,
          'unit': line.unit,
          'priceCents': line.priceCents,
          'quantity': line.quantity,
        },
    ],
  },
);
