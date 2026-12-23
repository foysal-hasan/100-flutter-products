import 'package:stockroom/core/core.dart';

import '../domain/movement.dart';
import '../domain/product.dart';
import '../domain/purchase_order.dart';
import '../domain/stock_count.dart';

RestRepository<Location> locationRepository(ApiClient api) =>
    RestRepository<Location>(
      api: api,
      path: '/locations',
      fromJson: (j) => Location(
        id: j['id'] as String,
        name: j['name'] as String,
        kind: LocationKind.values.byName(j['kind'] as String),
      ),
      toJson: (l) => {'id': l.id, 'name': l.name, 'kind': l.kind.name},
    );

RestRepository<Product> productRepository(ApiClient api) =>
    RestRepository<Product>(
      api: api,
      path: '/products',
      fromJson: (j) => Product(
        id: j['id'] as String,
        name: j['name'] as String,
        sku: j['sku'] as String,
        category: j['category'] as String,
        bin: j['bin'] as String,
        stock: (j['stock'] as Json).cast<String, int>(),
        reorderLevel: j['reorderLevel'] as int,
        cost: (j['cost'] as num).toDouble(),
        price: (j['price'] as num).toDouble(),
        supplierId: j['supplierId'] as String?,
        packSize: j['packSize'] as int? ?? 1,
      ),
      toJson: (p) => {
        'id': p.id,
        'name': p.name,
        'sku': p.sku,
        'category': p.category,
        'bin': p.bin,
        'stock': p.stock,
        'reorderLevel': p.reorderLevel,
        'cost': p.cost,
        'price': p.price,
        'supplierId': p.supplierId,
        'packSize': p.packSize,
      },
    );

RestRepository<Movement> movementRepository(ApiClient api) =>
    RestRepository<Movement>(
      api: api,
      path: '/movements',
      fromJson: (j) => Movement(
        id: j['id'] as String,
        productId: j['productId'] as String,
        productName: j['productName'] as String,
        type: MovementType.values.byName(j['type'] as String),
        quantity: j['quantity'] as int,
        reason: j['reason'] as String,
        date: DateTime.parse(j['date'] as String),
        locationId: j['locationId'] as String,
        toLocationId: j['toLocationId'] as String?,
        actor: j['actor'] as String? ?? '',
        reference: j['reference'] as String? ?? '',
        reverses: j['reverses'] as String?,
      ),
      toJson: (m) => {
        'id': m.id,
        'productId': m.productId,
        'productName': m.productName,
        'type': m.type.name,
        'quantity': m.quantity,
        'reason': m.reason,
        'date': m.date.toIso8601String(),
        'locationId': m.locationId,
        'toLocationId': m.toLocationId,
        'actor': m.actor,
        'reference': m.reference,
        'reverses': m.reverses,
      },
    );

RestRepository<Supplier> supplierRepository(ApiClient api) =>
    RestRepository<Supplier>(
      api: api,
      path: '/suppliers',
      fromJson: (j) => Supplier(
        id: j['id'] as String,
        name: j['name'] as String,
        contact: j['contact'] as String,
        email: j['email'] as String,
        phone: j['phone'] as String,
        leadDays: j['leadDays'] as int,
        minimumOrder: (j['minimumOrder'] as num).toDouble(),
      ),
      toJson: (s) => {
        'id': s.id,
        'name': s.name,
        'contact': s.contact,
        'email': s.email,
        'phone': s.phone,
        'leadDays': s.leadDays,
        'minimumOrder': s.minimumOrder,
      },
    );

RestRepository<PurchaseOrder> orderRepository(ApiClient api) =>
    RestRepository<PurchaseOrder>(
      api: api,
      path: '/orders',
      fromJson: (j) => PurchaseOrder(
        id: j['id'] as String,
        number: j['number'] as String,
        supplierId: j['supplierId'] as String,
        locationId: j['locationId'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        expected: DateTime.parse(j['expected'] as String),
        status: OrderStatus.values.byName(j['status'] as String),
        lines: [
          for (final l in (j['lines'] as List<dynamic>).cast<Json>())
            OrderLine(
              productId: l['productId'] as String,
              name: l['name'] as String,
              ordered: l['ordered'] as int,
              received: l['received'] as int,
              unitCost: (l['unitCost'] as num).toDouble(),
            ),
        ],
      ),
      toJson: (o) => {
        'id': o.id,
        'number': o.number,
        'supplierId': o.supplierId,
        'locationId': o.locationId,
        'createdAt': o.createdAt.toIso8601String(),
        'expected': o.expected.toIso8601String(),
        'status': o.status.name,
        'lines': [
          for (final l in o.lines)
            {
              'productId': l.productId,
              'name': l.name,
              'ordered': l.ordered,
              'received': l.received,
              'unitCost': l.unitCost,
            },
        ],
      },
    );

RestRepository<StockCount> countRepository(ApiClient api) =>
    RestRepository<StockCount>(
      api: api,
      path: '/counts',
      fromJson: (j) => StockCount(
        id: j['id'] as String,
        number: j['number'] as String,
        locationId: j['locationId'] as String,
        startedAt: DateTime.parse(j['startedAt'] as String),
        countedBy: j['countedBy'] as String,
        status: CountStatus.values.byName(j['status'] as String),
        lines: [
          for (final l in (j['lines'] as List<dynamic>).cast<Json>())
            CountLine(
              productId: l['productId'] as String,
              name: l['name'] as String,
              bin: l['bin'] as String,
              expected: l['expected'] as int,
              counted: l['counted'] as int?,
            ),
        ],
      ),
      toJson: (c) => {
        'id': c.id,
        'number': c.number,
        'locationId': c.locationId,
        'startedAt': c.startedAt.toIso8601String(),
        'countedBy': c.countedBy,
        'status': c.status.name,
        'lines': [
          for (final l in c.lines)
            {
              'productId': l.productId,
              'name': l.name,
              'bin': l.bin,
              'expected': l.expected,
              'counted': l.counted,
            },
        ],
      },
    );
