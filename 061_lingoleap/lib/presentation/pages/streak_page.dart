import 'package:lingoleap/core/core.dart';

import '../../domain/learner.dart';
import '../study_context.dart';
import '../widgets/palette.dart';
import 'shop_page.dart';

/// Streak details with a browsable month calendar.
class StreakPage extends StatefulWidget {
  const StreakPage({super.key});

  @override
  State<StreakPage> createState() => _StreakPageState();
}

class _StreakPageState extends State<StreakPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final learner = context.watchLearner;
    if (learner == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final now = DateTime.now();
    final streak = learner.streakAt(now);
    final isSafe = learner.xpOn(now) > 0;
    final isCurrentMonth = _month.year == now.year && _month.month == now.month;
    return Scaffold(
      appBar: AppBar(title: const Text('Streak')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$streak',
                      style: context.text.displayLarge?.copyWith(
                        color: context.colors.tertiary,
                        height: 1,
                      ),
                    ),
                    Text(
                      streak == 1 ? 'day in a row' : 'days in a row',
                      style: context.text.titleLarge,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.local_fire_department_rounded,
                size: 112,
                color: isSafe
                    ? context.colors.tertiary
                    : context.colors.outlineVariant,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            isSafe
                ? 'Today is done. Come back tomorrow for day ${streak + 1}.'
                : 'Finish one session today to keep it going.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        Fmt.pattern('MMMM y', _month),
                        style: context.text.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Previous month',
                      onPressed: () => _shift(-1),
                      icon: const Icon(Icons.chevron_left_rounded),
                    ),
                    IconButton(
                      tooltip: 'Next month',
                      onPressed: isCurrentMonth ? null : () => _shift(1),
                      icon: const Icon(Icons.chevron_right_rounded),
                    ),
                  ],
                ),
                _Calendar(month: _month, learner: learner),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Longest streak',
                  value: '${learner.longestStreak}',
                  icon: Icons.emoji_events_rounded,
                  color: context.colors.tertiary,
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Freezes ready',
                  value: '${learner.freezes} of $maxFreezes',
                  icon: Icons.ac_unit_rounded,
                  color: gemColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => context.push<void>(const ShopPage()),
            child: const Text('Get a streak freeze'),
          ),
        ],
      ),
    );
  }
}

class _Calendar extends StatelessWidget {
  const _Calendar({required this.month, required this.learner});

  final DateTime month;
  final Learner learner;

  @override
  Widget build(BuildContext context) {
    final days = DateTime(month.year, month.month + 1, 0).day;
    final cells = <Widget>[
      for (final letter in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
        Center(child: Text(letter, style: context.text.labelMedium)),
      for (var i = 1; i < month.weekday; i++) const SizedBox(),
      for (var day = 1; day <= days; day++)
        _Day(date: DateTime(month.year, month.month, day), learner: learner),
    ];
    return GridView.count(
      crossAxisCount: 7,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      children: cells,
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.date, required this.learner});

  final DateTime date;
  final Learner learner;

  @override
  Widget build(BuildContext context) {
    final isActive = learner.xpOn(date) > 0;
    final isFrozen = learner.frozenDays.contains(date);
    final isToday = date.isSameDay(DateTime.now());
    final color = isActive
        ? context.colors.tertiary
        : isFrozen
        ? gemColor
        : null;
    return Semantics(
      label:
          '${Fmt.dayMonth(date)}, ${isActive
              ? '${learner.xpOn(date)} XP'
              : isFrozen
              ? 'streak freeze'
              : 'no practice'}',
      excludeSemantics: true,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: isToday
              ? Border.all(color: context.colors.primary, width: 2)
              : null,
        ),
        child: isFrozen
            ? const Icon(Icons.ac_unit_rounded, size: 18, color: Colors.white)
            : Text(
                '${date.day}',
                style: context.text.labelLarge?.copyWith(
                  color: isActive
                      ? context.colors.onTertiary
                      : date.isAfter(DateTime.now())
                      ? context.colors.onSurfaceVariant.withValues(alpha: 0.5)
                      : context.colors.onSurface,
                ),
              ),
      ),
    );
  }
}
