import 'package:nestling/core/core.dart';

import '../../domain/delivery.dart';

/// Delivery days and the free time windows of the chosen one.
class SlotPicker extends StatelessWidget {
  const SlotPicker({
    super.key,
    required this.leadDays,
    required this.assemblyMinutes,
    required this.day,
    required this.window,
    required this.onChanged,
  });

  final int leadDays;
  final int assemblyMinutes;
  final DateTime? day;
  final DeliveryWindow? window;
  final void Function(DateTime day, DeliveryWindow? window) onChanged;

  @override
  Widget build(BuildContext context) {
    final calendar = context.watch<CollectionCubit<DeliveryDay>>().items;
    final days = deliveryDays(
      DateTime.now(),
      calendar,
      leadDays: leadDays,
      assemblyMinutes: assemblyMinutes,
      count: 12,
    );
    final chosen = day ?? days.first;
    final free = freeWindows(
      chosen,
      calendar,
      assemblyMinutes: assemblyMinutes,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) => _DayTile(
              days[index],
              isSelected: days[index] == chosen,
              onTap: () => onChanged(days[index], null),
            ),
          ),
        ),
        const SizedBox(height: Gap.md),
        Row(
          spacing: 8,
          children: [
            for (final option in DeliveryWindow.values)
              Expanded(
                child: Material(
                  color: option == window
                      ? context.colors.primary
                      : context.colors.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(color: context.colors.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: free.contains(option)
                        ? () => onChanged(chosen, option)
                        : null,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        free.contains(option) ? option.label : 'Full',
                        textAlign: TextAlign.center,
                        style: context.text.titleSmall?.copyWith(
                          color: option == window
                              ? context.colors.onPrimary
                              : free.contains(option)
                              ? null
                              : context.colors.onSurfaceVariant.withValues(
                                  alpha: 0.6,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile(this.day, {required this.isSelected, required this.onTap});

  final DateTime day;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? context.colors.onPrimary : null;
    return SizedBox(
      width: 64,
      child: AppCard(
        padding: const EdgeInsets.symmetric(vertical: 8),
        color: isSelected ? context.colors.primary : null,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              Fmt.pattern('EEE', day),
              style: context.text.labelMedium?.copyWith(color: color),
            ),
            Text(
              '${day.day}',
              style: context.text.titleLarge?.copyWith(color: color),
            ),
            Text(
              Fmt.pattern('MMM', day),
              style: context.text.labelSmall?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
