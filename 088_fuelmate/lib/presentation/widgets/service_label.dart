import 'package:fuelmate/core/core.dart';

import '../../domain/service.dart';
import '../../domain/units.dart';

/// `In 420 km or 12 days`, or how far overdue.
String serviceLabel(ServiceStatus status, UnitSystem units) {
  final km = status.remainingKm;
  final days = status.remainingDays;
  String plural(int count) => '$count ${count == 1 ? 'day' : 'days'}';
  if (status.urgency == ServiceUrgency.overdue) {
    return [
      if (km != null && km < 0) '${units.distance(-km)} overdue',
      if (days != null && days < 0) '${plural(-days)} overdue',
      if ((km == null || km >= 0) && (days == null || days >= 0)) 'Due now',
    ].join(', ');
  }
  return 'In ${[if (km != null) units.distance(km), if (days != null) days > 60 ? '${(days / 30.4).round()} months' : plural(days)].join(' or ')}';
}

/// `Every 10,000 km or 12 months`.
String intervalLabel(ServiceTask task, UnitSystem units) =>
    'Every ${[if (task.intervalKm != null) units.distance(task.intervalKm!), if (task.intervalMonths case final months?) months == 1 ? 'month' : '$months months'].join(' or ')}';

/// Thin bar that fills as the interval is used up.
class WearBar extends StatelessWidget {
  const WearBar({super.key, required this.wear, required this.color});

  final double wear;
  final Color color;

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: wear.clamp(0.0, 1.0),
    minHeight: 6,
    borderRadius: BorderRadius.circular(6),
    color: color,
    backgroundColor: color.withValues(alpha: 0.14),
  );
}
