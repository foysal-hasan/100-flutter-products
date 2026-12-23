import 'package:packlight/core/core.dart';

import '../../domain/trip.dart';
import '../pack_context.dart';

class ToggleChip extends StatelessWidget {
  const ToggleChip({
    super.key,
    required this.label,
    required this.isOn,
    required this.onChanged,
  });

  final String label;
  final bool isOn;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(
      label,
      style: TextStyle(
        color: isOn ? context.colors.onPrimary : context.colors.onSurface,
      ),
    ),
    selected: isOn,
    disabledColor: context.colors.primary,
    onSelected: onChanged,
  );
}

class ListPreview extends StatelessWidget {
  const ListPreview({super.key, required this.items, required this.skipped});

  final List<PackItem> items;
  final List<String> skipped;

  @override
  Widget build(BuildContext context) => AppCard(
    color: context.colors.primary.withValues(alpha: 0.07),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(
          '${plural(items.length, 'item')}, '
          '${context.unit.large(items.fold(0, (sum, i) => sum + i.totalGrams))}',
          style: context.text.titleLarge,
        ),
        Text(
          items.take(9).map((i) => i.label).join(', '),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        if (skipped.isNotEmpty)
          Text(
            'Left out, you never used it: ${skipped.join(', ')}',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.primary,
            ),
          ),
      ],
    ),
  );
}
