import 'package:fastwindow/core/core.dart';

import '../../domain/fast.dart';
import '../../domain/intake.dart';
import '../widgets/fast_context.dart';
import '../widgets/fast_ring.dart';
import '../widgets/layout.dart';
import '../widgets/meal_tile.dart';
import '../widgets/timer_cards.dart';
import 'meal_sheet.dart';
import 'water_page.dart';

/// Food, water and fasting of one day.
class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key, this.day});

  /// First day shown when pushed from another page.
  final DateTime? day;

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  late DateTime _day = (widget.day ?? DateTime.now()).dateOnly;

  void _move(int days) =>
      setState(() => _day = DateTime(_day.year, _day.month, _day.day + days));

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = _day.isSameDay(now);
    final meals = context.meals.where((m) => m.at.isSameDay(_day)).toList()
      ..sort((a, b) => a.at.compareTo(b.at));
    return Scaffold(
      appBar: AppBar(
        title: Text(isToday ? 'Today' : Fmt.weekday(_day)),
        actions: [
          IconButton(
            tooltip: 'Previous day',
            onPressed: () => _move(-1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          IconButton(
            tooltip: 'Next day',
            onPressed: isToday ? null : () => _move(1),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<Meal>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            _DialCard(day: _day, meals: meals),
            const SizedBox(height: 12),
            WaterCard(day: isToday ? null : _day),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push<void>(WaterPage(day: _day)),
                child: const Text('Every drink'),
              ),
            ),
            SectionHeader(
              'Meals',
              actionLabel: 'Add meal',
              onAction: () => context.sheet<void>((_) => MealSheet(day: _day)),
              padding: const EdgeInsets.only(bottom: 12),
            ),
            if (meals.isEmpty)
              AppCard(
                child: Text(
                  isToday
                      ? 'Nothing yet. Add what you eat to see your real eating window.'
                      : 'No meals were written down.',
                ),
              ),
            for (final meal in meals) MealTile(meal: meal),
          ],
        ),
      ),
    );
  }
}

class _DialCard extends StatelessWidget {
  const _DialCard({required this.day, required this.meals});

  final DateTime day;
  final List<Meal> meals;

  int _minutes(DateTime at) => at.hour * 60 + at.minute;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isToday = day.isSameDay(now);
    final spans = fastingSpans(day, context.fasts, now);
    final fasted = spans.fold<int>(0, (sum, s) => sum + s.$2 - s.$1);
    final eating = meals.length < 2
        ? null
        : meals.last.at.difference(meals.first.at);
    return AppCard(
      child: Row(
        children: [
          DayDial(
            size: 164,
            spans: spans,
            meals: [for (final m in meals) _minutes(m.at)],
            now: isToday ? _minutes(now) : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${meals.length}', style: context.text.headlineSmall),
                Text(
                  meals.length == 1 ? 'meal' : 'meals',
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              spacing: 16,
              children: [
                Metric(
                  label: isToday ? 'Fasted so far' : 'Fasted',
                  value: formatHours(Duration(minutes: fasted)),
                ),
                Metric(
                  label: 'First to last bite',
                  value: eating == null ? '--' : formatHours(eating),
                ),
              ].map((m) => SizedBox(width: double.infinity, child: m)).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
