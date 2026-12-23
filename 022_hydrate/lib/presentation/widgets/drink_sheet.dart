import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../cubits/prefs_cubit.dart';
import 'beverage_style.dart';

/// Picks a drink, exact volume and time. Pops a [Drink].
class DrinkSheet extends StatefulWidget {
  const DrinkSheet({super.key, this.initial, this.day});

  final Drink? initial;

  /// Logs on this day instead of today.
  final DateTime? day;

  @override
  State<DrinkSheet> createState() => _DrinkSheetState();
}

class _DrinkSheetState extends State<DrinkSheet> {
  late String _beverage = widget.initial?.beverageId ?? 'water';
  late double _ml = (widget.initial?.millilitres ?? 300).toDouble();
  late DateTime _at = widget.initial?.at ?? _defaultTime;

  DateTime get _defaultTime {
    final now = DateTime.now();
    final day = widget.day;
    return day == null || day.isSameDay(now)
        ? now
        : DateTime(day.year, day.month, day.day, 12);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_at),
    );
    if (picked == null || !mounted) return;
    final at = DateTime(
      _at.year,
      _at.month,
      _at.day,
      picked.hour,
      picked.minute,
    );
    if (at.isAfter(DateTime.now())) {
      context.toast('That time is still ahead');
      return;
    }
    setState(() => _at = at);
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<CollectionCubit<Beverage>>().items;
    final choices = [
      for (final b in all)
        if (!b.archived || b.id == widget.initial?.beverageId) b,
    ];
    final beverage =
        choices.where((b) => b.id == _beverage).firstOrNull ?? Beverage.unknown;
    final ml = _ml.round();
    final unit = context.unit;
    final facts = [
      'Counts as ${unit.format(beverage.hydration(ml))}',
      if (beverage.caffeine > 0) '${beverage.caffeineIn(ml)} mg caffeine',
      if (beverage.sugar > 0) '${beverage.sugarIn(ml)} g sugar',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.initial == null ? 'Add a drink' : 'Edit drink',
                style: context.text.titleLarge,
              ),
            ),
            TextButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.schedule_rounded, size: 18),
              label: Text(Fmt.time(_at)),
            ),
          ],
        ),
        const SizedBox(height: Gap.md),
        SizedBox(
          height: 92,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: choices.length,
            separatorBuilder: (_, _) => const SizedBox(width: 6),
            itemBuilder: (context, index) => _BeverageChoice(
              choices[index],
              selected: choices[index].id == _beverage,
              onTap: () => setState(() => _beverage = choices[index].id),
            ),
          ),
        ),
        const SizedBox(height: Gap.lg),
        Row(
          children: [
            IconButton.filledTonal(
              tooltip: 'Less',
              onPressed: _ml <= 20
                  ? null
                  : () => setState(() => _ml = (_ml - 10).clamp(20, 1500)),
              icon: const Icon(Icons.remove_rounded),
            ),
            Expanded(
              child: Text(
                unit.format(ml),
                textAlign: TextAlign.center,
                style: context.text.displaySmall,
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'More',
              onPressed: _ml >= 1500
                  ? null
                  : () => setState(() => _ml = (_ml + 10).clamp(20, 1500)),
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        Slider(
          value: _ml,
          min: 20,
          max: 1500,
          onChanged: (v) => setState(() => _ml = (v / 10).round() * 10),
        ),
        Text(
          facts.join(' · '),
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(
          onPressed: () => context.pop(
            Drink(
              id: widget.initial?.id ?? newId(),
              beverageId: _beverage,
              millilitres: ml,
              at: _at,
            ),
          ),
          child: const Text('Save drink'),
        ),
      ],
    );
  }
}

class _BeverageChoice extends StatelessWidget {
  const _BeverageChoice(
    this.beverage, {
    required this.selected,
    required this.onTap,
  });

  final Beverage beverage;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: onTap,
    child: Container(
      width: 84,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: selected ? context.colors.surfaceContainerLow : null,
        border: Border.all(
          width: selected ? 2 : 1,
          color: selected
              ? context.colors.primary
              : context.colors.outlineVariant,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BeverageBadge(beverage, size: 36),
          const SizedBox(height: 6),
          Text(
            beverage.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelSmall,
          ),
        ],
      ),
    ),
  );
}
