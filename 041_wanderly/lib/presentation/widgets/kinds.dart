import 'package:wanderly/core/core.dart';

import '../../domain/alerts.dart';
import '../../domain/booking.dart';
import '../../domain/trip.dart';

extension ActivityStyle on ActivityKind {
  String get label => switch (this) {
    ActivityKind.sight => 'Sights',
    ActivityKind.food => 'Food',
    ActivityKind.transport => 'Transport',
    ActivityKind.stay => 'Stay',
    ActivityKind.shopping => 'Shopping',
  };

  IconData get icon => switch (this) {
    ActivityKind.sight => Icons.photo_camera_outlined,
    ActivityKind.food => Icons.restaurant_rounded,
    ActivityKind.transport => Icons.directions_transit_rounded,
    ActivityKind.stay => Icons.hotel_outlined,
    ActivityKind.shopping => Icons.shopping_bag_outlined,
  };

  Color get color => const [
    Color(0xFF3B82F6),
    Color(0xFFF97316),
    Color(0xFF8B5CF6),
    Color(0xFF0D9488),
    Color(0xFFDB2777),
  ][index];
}

extension BookingStyle on BookingKind {
  String get label => switch (this) {
    BookingKind.flight => 'Flight',
    BookingKind.stay => 'Stay',
    BookingKind.train => 'Train',
    BookingKind.tour => 'Tour',
    BookingKind.table => 'Table',
  };

  IconData get icon => switch (this) {
    BookingKind.flight => Icons.flight_takeoff_rounded,
    BookingKind.stay => Icons.hotel_rounded,
    BookingKind.train => Icons.train_rounded,
    BookingKind.tour => Icons.local_activity_rounded,
    BookingKind.table => Icons.restaurant_rounded,
  };

  Color get color => const [
    Color(0xFF3B82F6),
    Color(0xFF0D9488),
    Color(0xFF8B5CF6),
    Color(0xFFDB2777),
    Color(0xFFF97316),
  ][index];
}

extension AlertStyle on AlertKind {
  IconData get icon => switch (this) {
    AlertKind.departure => Icons.luggage_rounded,
    AlertKind.refund => Icons.event_busy_rounded,
    AlertKind.payment => Icons.credit_card_rounded,
    AlertKind.budget => Icons.savings_rounded,
    AlertKind.clash => Icons.warning_amber_rounded,
    AlertKind.passport => Icons.badge_rounded,
    AlertKind.settle => Icons.handshake_rounded,
  };

  Color get color => switch (this) {
    AlertKind.departure => const Color(0xFF0D9488),
    AlertKind.refund || AlertKind.payment => const Color(0xFFF97316),
    AlertKind.budget || AlertKind.clash => const Color(0xFFDC2626),
    AlertKind.passport => const Color(0xFF3B82F6),
    AlertKind.settle => const Color(0xFF8B5CF6),
  };
}

/// Tinted rounded square with an icon.
class KindBadge extends StatelessWidget {
  const KindBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: Icon(icon, color: color, size: size * 0.5),
  );
}
