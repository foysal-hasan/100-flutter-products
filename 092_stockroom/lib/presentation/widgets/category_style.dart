import 'package:stockroom/core/core.dart';

import '../../domain/purchase_order.dart';
import '../../domain/stock_count.dart';

Color categoryColor(String category) => switch (category) {
  'Fasteners' => const Color(0xFF64748B),
  'Tools' => const Color(0xFFEA580C),
  'Electrical' => const Color(0xFFCA8A04),
  'Safety' => const Color(0xFF16A34A),
  _ => const Color(0xFF2563EB),
};

IconData categoryIcon(String category) => switch (category) {
  'Fasteners' => Icons.hardware,
  'Tools' => Icons.handyman,
  'Electrical' => Icons.bolt,
  'Safety' => Icons.health_and_safety,
  _ => Icons.format_paint,
};

extension OrderStatusColor on OrderStatus {
  Color get color => switch (this) {
    OrderStatus.draft => const Color(0xFF64748B),
    OrderStatus.ordered => const Color(0xFF2563EB),
    OrderStatus.partial => const Color(0xFFD97706),
    OrderStatus.received => const Color(0xFF059669),
    OrderStatus.cancelled => const Color(0xFFDC2626),
  };
}

extension CountStatusColor on CountStatus {
  Color get color => switch (this) {
    CountStatus.counting => const Color(0xFF2563EB),
    CountStatus.review => const Color(0xFFD97706),
    CountStatus.posted => const Color(0xFF059669),
  };
}
