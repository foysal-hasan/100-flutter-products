import 'package:nutrilog/core/core.dart';

import '../../domain/diary.dart';
import '../../domain/nutrition.dart';
import '../../domain/profile.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/day_view.dart';
import 'highlights_page.dart';
import 'preferences_page.dart';

class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  DateTime _day = DateTime.now().dateOnly;

  @override
  Widget build(BuildContext context) {
    final name = context.select((AccountCubit c) => c.state.user?.name) ?? '';
    final seen =
        context.select((PrefsCubit c) => c.state.highlightsSeen) ??
        addDays(DateTime.now().dateOnly, -3);
    final unread = highlights(
      context.watchDiary(),
      context.watch<CollectionCubit<WeighIn>>().items,
      DateTime.now(),
      energy: context.energy,
    ).where((h) => h.date.isAfter(seen)).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diary'),
        actions: [
          IconButton(
            tooltip: 'Highlights',
            onPressed: () => context.push<void>(const HighlightsPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.auto_awesome_outlined),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const PreferencesPage()),
            icon: Avatar(name, size: 32, color: context.colors.primary),
          ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: Column(
        children: [
          _WeekStrip(
            selected: _day,
            onSelected: (day) => setState(() => _day = day),
          ),
          Expanded(child: DayView(day: _day)),
        ],
      ),
    );
  }
}

/// The week around [selected] with a fill per day, plus week arrows.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.selected, required this.onSelected});

  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().dateOnly;
    final diary = context.watchDiary();
    final monday = addDays(selected, 1 - selected.weekday);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous week',
            visualDensity: VisualDensity.compact,
            onPressed: () => onSelected(addDays(selected, -7)),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          for (var i = 0; i < 7; i++)
            Expanded(child: _dayCell(context, addDays(monday, i), diary)),
          IconButton(
            tooltip: 'Next week',
            visualDensity: VisualDensity.compact,
            onPressed: addDays(monday, 7).isAfter(addDays(today, 7))
                ? null
                : () => onSelected(addDays(selected, 7)),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }

  Widget _dayCell(BuildContext context, DateTime day, Diary diary) {
    final isSelected = day == selected;
    final isToday = day.isSameDay(DateTime.now());
    final fill = ratio(diary.eatenOn(day).calories, diary.budgetOn(day));
    return Semantics(
      button: true,
      selected: isSelected,
      label: Fmt.weekday(day),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => onSelected(day),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          margin: const EdgeInsets.symmetric(horizontal: 1),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isSelected
                ? context.colors.primary.withValues(alpha: 0.14)
                : null,
          ),
          child: Column(
            children: [
              Text(
                Fmt.pattern('EEEEE', day),
                style: context.text.labelSmall?.copyWith(
                  color: isToday
                      ? context.colors.primary
                      : context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              ProgressRing(
                value: fill,
                size: 30,
                thickness: 3,
                color: fill > 1.1 ? context.colors.tertiary : null,
                child: Text(
                  '${day.day}',
                  style: context.text.labelSmall?.copyWith(
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    color: isToday ? context.colors.primary : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
