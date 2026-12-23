import 'package:ridewave/core/core.dart';

import '../../domain/place.dart';
import '../../domain/pricing.dart';
import '../../domain/wallet.dart';

IconData rideIcon(RideType type) => switch (type) {
  RideType.moto => Icons.two_wheeler_rounded,
  RideType.wave => Icons.directions_car_filled_rounded,
  RideType.comfort => Icons.local_taxi_rounded,
  RideType.van => Icons.airport_shuttle_rounded,
};

IconData placeIcon(PlaceKind kind) => switch (kind) {
  PlaceKind.home => Icons.home_rounded,
  PlaceKind.work => Icons.work_rounded,
  PlaceKind.favourite => Icons.bookmark_rounded,
};

IconData paymentIcon(PaymentKind kind) => switch (kind) {
  PaymentKind.card => Icons.credit_card_rounded,
  PaymentKind.wavecash => Icons.waves_rounded,
  PaymentKind.cash => Icons.payments_outlined,
};

/// Rounded square icon used as the leading element of rows.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.color, this.size = 44});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: (color ?? context.colors.onSurface).withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    child: Icon(
      icon,
      size: size * 0.5,
      color: color ?? context.colors.onSurface,
    ),
  );
}

/// Title and subtitle row that never wraps.
class RowTile extends StatelessWidget {
  const RowTile({
    super.key,
    required this.leading,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(vertical: 10),
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: padding,
      child: Row(
        children: [
          leading,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 10), trailing!],
        ],
      ),
    ),
  );
}

class InfoRow extends StatelessWidget {
  const InfoRow(
    this.label,
    this.value, {
    super.key,
    this.strong = false,
    this.color,
  });

  final String label;
  final String value;
  final bool strong;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final style = strong ? context.text.titleMedium : context.text.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: strong
                  ? style
                  : style?.copyWith(color: context.colors.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: style?.copyWith(
              color: color,
              fontWeight: strong ? FontWeight.w700 : FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Pickup, stops and destination joined by a line.
class RouteSummary extends StatelessWidget {
  const RouteSummary({
    super.key,
    required this.points,
    this.showAddress = true,
  });

  final List<Place> points;
  final bool showAddress;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, point) in points.indexed)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 14,
                child: Column(
                  children: [
                    const SizedBox(height: 5),
                    RouteDot(isStart: i == 0),
                    if (i < points.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.only(top: 3),
                          color: context.colors.outlineVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: i < points.length - 1 ? 14 : 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        point.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                      if (showAddress)
                        Text(
                          point.address,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

class RouteDot extends StatelessWidget {
  const RouteDot({super.key, required this.isStart});

  final bool isStart;

  @override
  Widget build(BuildContext context) => Container(
    width: 11,
    height: 11,
    decoration: BoxDecoration(
      color: isStart ? context.colors.tertiary : context.colors.onSurface,
      borderRadius: BorderRadius.circular(isStart ? 6 : 3),
    ),
  );
}
