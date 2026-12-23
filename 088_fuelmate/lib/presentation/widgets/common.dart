import 'package:fuelmate/core/core.dart';

import '../../domain/costs.dart';
import '../../domain/service.dart';

const goodColor = Color(0xFF15803D);
const warnColor = Color(0xFFB45309);

/// Lifts dark tones so they stay readable on dark surfaces.
Color readable(BuildContext context, Color color) =>
    Theme.of(context).brightness == Brightness.dark
    ? Color.lerp(color, Colors.white, 0.42)!
    : color;

Color urgencyColor(BuildContext context, ServiceUrgency urgency) =>
    switch (urgency) {
      ServiceUrgency.overdue => context.colors.error,
      ServiceUrgency.soon => readable(context, warnColor),
      ServiceUrgency.fine => readable(context, goodColor),
    };

Color categoryColor(CostCategory category) => switch (category) {
  CostCategory.fuel => const Color(0xFFDC2626),
  CostCategory.service => const Color(0xFF3F6DB5),
  CostCategory.insurance => const Color(0xFF0E9F8E),
  CostCategory.tax => const Color(0xFF7D5BC4),
  CostCategory.tyres => const Color(0xFF5B6675),
  CostCategory.parking => const Color(0xFFE08A00),
  CostCategory.toll => const Color(0xFFC2499B),
  CostCategory.wash => const Color(0xFF2D9CDB),
  CostCategory.other => const Color(0xFF8A8F98),
};

IconData categoryIcon(CostCategory category) => switch (category) {
  CostCategory.fuel => Icons.local_gas_station_rounded,
  CostCategory.service => Icons.build_rounded,
  CostCategory.insurance => Icons.verified_user_rounded,
  CostCategory.tax => Icons.account_balance_rounded,
  CostCategory.tyres => Icons.tire_repair_rounded,
  CostCategory.parking => Icons.local_parking_rounded,
  CostCategory.toll => Icons.toll_rounded,
  CostCategory.wash => Icons.local_car_wash_rounded,
  CostCategory.other => Icons.receipt_rounded,
};

extension UndoContext on BuildContext {
  /// Deletes [item] and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = read<CollectionCubit<T>>()..remove(item.id);
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.add(item),
          ),
        ),
      );
  }
}

class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tone = readable(context, color);
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Icon(icon, size: 21, color: tone),
    );
  }
}

/// Label on the left, value on the right.
class FactRow extends StatelessWidget {
  const FactRow(this.label, this.value, {super.key, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: context.colors.onSurfaceVariant)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.text.titleSmall?.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}

/// Bordered group of [FactRow]s.
class FactCard extends StatelessWidget {
  const FactCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Column(children: children),
  );
}
