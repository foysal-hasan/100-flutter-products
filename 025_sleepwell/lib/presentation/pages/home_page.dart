import 'package:sleepwell/core/core.dart';

import '../../domain/analysis.dart';
import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import '../widgets/night_report.dart';
import '../widgets/tonight_card.dart';
import 'debt_page.dart';
import 'dream_form_page.dart';
import 'factors_page.dart';
import 'night_form_page.dart';
import 'night_page.dart';
import 'notices_page.dart';
import 'preferences_page.dart';
import 'week_page.dart';
import '../widgets/moon.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static String _greeting(int hour) => switch (hour) {
    >= 5 && < 12 => 'Good morning',
    >= 12 && < 17 => 'Good afternoon',
    >= 17 && < 22 => 'Good evening',
    _ => 'Good night',
  };

  @override
  Widget build(BuildContext context) {
    final name = context.select((AccountCubit c) => c.state.user?.name) ?? '';
    final now = DateTime.now();
    final seen =
        context.watch<NoticesSeenCubit>().state ??
        DateTime(now.year, now.month, now.day - 4);
    final unread = context
        .watchNotices()
        .where((n) => n.date.isAfter(seen))
        .length;
    return Scaffold(
      appBar: AppBar(
        title: Text('${_greeting(now.hour)}, ${name.split(' ').first}'),
        actions: [
          IconButton(
            tooltip: 'Notices',
            onPressed: () => context.push<void>(const NoticesPage()),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              child: const Icon(Icons.notifications_none_rounded),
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
      body: CollectionView<Night>(
        builder: (context, _) {
          final nights = context.watchNights();
          final last = nights.firstOrNull;
          final missing =
              last == null || !last.wakeTime.isSameDay(now) && now.hour >= 5;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              const TonightCard(),
              SectionHeader(
                last == null || last.wakeTime.isSameDay(now)
                    ? 'Last night'
                    : 'Latest night',
                actionLabel: 'Log sleep',
                onAction: () => context.push<void>(const NightFormPage()),
              ),
              if (last == null)
                EmptyState(
                  icon: Icons.nightlight_outlined,
                  title: 'No nights yet',
                  message: 'Log your sleep to see your first moon.',
                  actionLabel: 'Log last night',
                  onAction: () => context.push<void>(const NightFormPage()),
                )
              else ...[
                if (missing) ...[
                  AppCard(
                    onTap: () => context.push<void>(const NightFormPage()),
                    child: Row(
                      children: [
                        Icon(Icons.wb_twilight_rounded, color: context.amber),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'How did you sleep last night?',
                            style: context.text.titleSmall,
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: Gap.md),
                ],
                NightHero(
                  last,
                  onTap: () => context.push<void>(NightPage(id: last.id)),
                ),
                const SizedBox(height: Gap.md),
                OutlinedButton.icon(
                  onPressed: () =>
                      context.push<void>(DreamFormPage(date: last.wakeTime)),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Write down a dream'),
                ),
                const SizedBox(height: Gap.md),
                const _Facts(),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts();

  @override
  Widget build(BuildContext context) {
    final nights = context.watchNights();
    final debt = context.watchDebt();
    final goal = context.plan.goalHours;
    final effect = factorEffects(nights, goal).firstOrNull;
    final week = WeekReport(nights, nights.first.wakeTime, goal);
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _Fact(
            icon: Icons.hourglass_bottom_rounded,
            title: debt < 30
                ? 'No sleep debt'
                : 'You owe ${hoursMinutes(Duration(minutes: debt))}',
            detail: 'Over the last two weeks',
            page: const DebtPage(),
          ),
          const Divider(indent: 56),
          _Fact(
            icon: Icons.calendar_view_week_rounded,
            title: '${hoursMinutes(week.averageSleep)} a night',
            detail: 'Week from ${Fmt.dayMonth(week.start)}',
            page: WeekPage(day: week.start),
          ),
          if (effect != null) ...[
            const Divider(indent: 56),
            _Fact(
              icon: factorIcon(effect.factor),
              title:
                  '${effect.factor.label}: ${effect.points > 0 ? '+' : ''}${effect.points.round()} points',
              detail: 'Your strongest pattern in ${effect.nights} nights',
              page: const FactorsPage(),
            ),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.title,
    required this.detail,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: context.colors.primary),
    title: Text(title),
    subtitle: Text(detail),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(page),
  );
}
