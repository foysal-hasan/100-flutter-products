import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../../domain/hydration_book.dart';
import '../../domain/rhythm.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/boost_sheet.dart';
import '../widgets/drink_sheet.dart';
import '../widgets/drink_tile.dart';
import '../widgets/quick_cups.dart';
import '../widgets/water_vessel.dart';
import 'preferences_page.dart';
import 'reminders_page.dart';

class TodayPage extends StatelessWidget {
  const TodayPage({super.key});

  Future<void> _custom(BuildContext context) async {
    final drink = await context.sheet<Drink>((_) => const DrinkSheet());
    if (drink != null && context.mounted) context.logDrink(drink, 'Drink');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(Fmt.pattern('EEEE d MMMM', DateTime.now())),
      actions: [
        IconButton(
          tooltip: 'Reminders',
          onPressed: () => context.push<void>(const RemindersPage()),
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const PreferencesPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    body: CollectionView<Drink>(
      builder: (context, _) {
        final now = DateTime.now();
        final book = context.watchBook();
        final unit = context.unit;
        final rhythm = context.select((PrefsCubit c) => c.state.rhythm);
        final goal = book.goalOn(now);
        final total = book.totalOn(now);
        final left = goal - total;
        final today = book.on(now);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Center(
              child: WaterVessel(
                size: 250,
                level: total / goal,
                pace: rhythm.elapsed(now),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(unit.large(total), style: context.text.displayMedium),
                    Text(
                      'of ${unit.large(goal)}',
                      style: context.text.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: Gap.lg),
            Text(
              left > 0
                  ? '${unit.format(left)} to go'
                  : 'Goal reached. Nicely done!',
              textAlign: TextAlign.center,
              style: context.text.titleLarge,
            ),
            const SizedBox(height: Gap.xs),
            _PaceLine(book: book, goal: goal, total: total),
            const SizedBox(height: Gap.xl),
            QuickCups(onOther: () => _custom(context)),
            const SizedBox(height: Gap.md),
            _BoostCard(boost: book.boostOn(now)),
            SectionHeader(
              'Today',
              actionLabel: '${book.streak(now)} day streak',
              onAction: () => AppShell.goTo(context, 1),
            ),
            if (today.isEmpty)
              Text(
                'Your first glass is waiting.',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            for (final drink in today) DrinkTile(drink),
          ],
        );
      },
    ),
  );
}

class _PaceLine extends StatelessWidget {
  const _PaceLine({
    required this.book,
    required this.goal,
    required this.total,
  });

  final HydrationBook book;
  final int goal;
  final int total;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final prefs = context.watch<PrefsCubit>().state;
    final gap = total - prefs.rhythm.expected(goal, now);
    final next = !prefs.reminders
        ? null
        : planReminders(
            rhythm: prefs.rhythm,
            everyMinutes: prefs.everyMinutes,
            goal: goal,
            total: total,
            now: now,
            skipWhenAhead: prefs.skipWhenAhead,
          ).where((r) => r.amount > 0).firstOrNull;
    final pace = total >= goal
        ? 'Anything more is a bonus'
        : gap >= -150
        ? 'On pace for today'
        : '${prefs.unit.format(-gap)} behind your pace';
    return Text(
      next == null
          ? pace
          : '$pace. Next: ${prefs.unit.format(next.amount)} at ${Fmt.time(next.at)}',
      textAlign: TextAlign.center,
      style: context.text.bodyMedium?.copyWith(
        color: total < goal && gap < -150
            ? context.colors.tertiary
            : context.colors.onSurfaceVariant,
      ),
    );
  }
}

class _BoostCard extends StatelessWidget {
  const _BoostCard({required this.boost});

  final DayBoost boost;

  @override
  Widget build(BuildContext context) {
    final reasons = [
      if (boost.activeMinutes > 0) '${boost.activeMinutes} min exercise',
      if (boost.hot) 'hot day',
      if (boost.unwell) 'feeling unwell',
    ];
    final active = reasons.isNotEmpty;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      onTap: () => context.sheet<void>((_) => BoostSheet(boost: boost)),
      child: Row(
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            color: active
                ? context.colors.tertiary
                : context.colors.onSurfaceVariant,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  active
                      ? 'Goal raised by ${context.unit.format(boost.extra)}'
                      : 'Sweating more today?',
                  style: context.text.titleSmall,
                ),
                Text(
                  active
                      ? 'Because of ${reasons.join(' and ')}'
                      : 'Add exercise or heat to adjust the goal',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
