import 'package:pipeline_crm/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/team.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/activity_tile.dart';
import '../widgets/deal_card.dart';
import 'activity_form_page.dart';

class ActivitiesPage extends StatefulWidget {
  const ActivitiesPage({super.key});

  @override
  State<ActivitiesPage> createState() => _ActivitiesPageState();
}

class _ActivitiesPageState extends State<ActivitiesPage> {
  var _everyone = false;
  ActivityType? _type;
  DateTime? _day;

  void _clear() => setState(() {
    _everyone = true;
    _type = null;
    _day = null;
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Activities'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: TextButton.icon(
            onPressed: () => setState(() => _everyone = !_everyone),
            icon: Icon(
              _everyone ? Icons.groups_outlined : Icons.person_outline_rounded,
              size: 18,
            ),
            label: Text(_everyone ? 'Whole team' : 'Only mine'),
          ),
        ),
      ],
    ),
    floatingActionButton: context.access.canCreate
        ? FloatingActionButton.extended(
            heroTag: 'new_activity',
            onPressed: () => context.push<void>(const ActivityFormPage()),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Activity'),
          )
        : null,
    body: CollectionView<Activity>(
      builder: (context, items) {
        final scoped = items
            .where(
              (a) =>
                  (_everyone || a.ownerId == currentMemberId) &&
                  (_type == null || a.type == _type),
            )
            .toList();
        final groups = agenda(
          scoped.where((a) => _day == null || a.due.isSameDay(_day!)),
          DateTime.now(),
        );
        final isEmpty = groups.values.every((g) => g.isEmpty);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            _WeekStrip(
              selected: _day,
              items: scoped,
              onSelected: (d) => setState(() => _day = d == _day ? null : d),
            ),
            const SizedBox(height: 12),
            ChoiceChips<ActivityType?>(
              values: const [null, ...ActivityType.values],
              selected: _type,
              labelOf: (t) => t?.label ?? 'All',
              onSelected: (t) => setState(() => _type = t),
            ),
            if (isEmpty)
              EmptyState(
                icon: Icons.event_available_rounded,
                title: 'Nothing here',
                message: 'No activities match this view.',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final MapEntry(:key, :value) in groups.entries)
              if (value.isNotEmpty) ...[
                SectionHeader(
                  '${key.label} (${value.length})',
                  padding: const EdgeInsets.only(top: 20, bottom: 10),
                ),
                RowGroup(children: [for (final a in value) ActivityTile(a)]),
              ],
          ],
        );
      },
    ),
  );
}

/// Yesterday plus the next six days with a dot for planned work.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.selected,
    required this.items,
    required this.onSelected,
  });

  final DateTime? selected;
  final List<Activity> items;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().dateOnly;
    return Row(
      spacing: 6,
      children: [
        for (var i = -1; i < 6; i++)
          () {
            final day = DateTime(today.year, today.month, today.day + i);
            final isSelected = selected == day;
            final isToday = i == 0;
            final tone = isSelected
                ? context.colors.onPrimary
                : context.colors.onSurface;
            final count = items
                .where((a) => !a.done && a.due.isSameDay(day))
                .length;
            return Expanded(
              child: Semantics(
                button: true,
                label: '${Fmt.weekday(day)}, $count open',
                excludeSemantics: true,
                child: Material(
                  color: isSelected
                      ? context.colors.primary
                      : context.colors.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isToday
                          ? context.colors.primary
                          : context.colors.outlineVariant,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onSelected(day),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(
                        children: [
                          Text(
                            Fmt.pattern('EEE', day),
                            style: context.text.labelSmall?.copyWith(
                              color: tone.withValues(alpha: 0.75),
                            ),
                          ),
                          Text(
                            '${day.day}',
                            style: context.text.titleMedium?.copyWith(
                              color: tone,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: count == 0
                                  ? Colors.transparent
                                  : isSelected
                                  ? tone
                                  : context.colors.tertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }(),
      ],
    );
  }
}
