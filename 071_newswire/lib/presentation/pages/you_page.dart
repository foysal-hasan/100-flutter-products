import 'package:newswire/core/core.dart';

import '../../domain/comment.dart';
import '../../domain/follow.dart';
import '../../domain/library.dart';
import '../../domain/reading.dart';
import '../reader_context.dart';
import '../widgets/article_widgets.dart';
import 'alerts_page.dart';
import 'following_page.dart';
import 'highlights_page.dart';
import 'history_page.dart';
import 'my_comments_page.dart';
import 'reader_settings_page.dart';
import 'topic_page.dart';

/// Reading habits and everything the reader owns.
class YouPage extends StatelessWidget {
  const YouPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AccountCubit>().state.user;
    final log = context.readingLog;
    final comments = context.all<Comment>().where((c) => c.isBy(user?.id));
    final interests = context.interests;
    final following = [
      FollowKind.section,
      FollowKind.reporter,
      FollowKind.topic,
    ].fold<int>(0, (sum, kind) => sum + interests.of(kind).length);
    return Scaffold(
      appBar: AppBar(
        title: Text(user?.name ?? 'You'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const ReaderSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _WeekCard(log),
          _SectionMix(log),
          const RuledHeader('Yours'),
          _LinkTile(
            icon: Icons.history_rounded,
            title: 'Reading history',
            count: {for (final r in log.readings) r.articleId}.length,
            page: const HistoryPage(),
          ),
          _LinkTile(
            icon: Icons.border_color_rounded,
            title: 'Highlights and notes',
            count: context.all<Highlight>().length,
            page: const HighlightsPage(),
          ),
          _LinkTile(
            icon: Icons.forum_outlined,
            title: 'My comments',
            count: comments.length,
            page: const MyCommentsPage(),
          ),
          _LinkTile(
            icon: Icons.interests_outlined,
            title: 'Interests',
            count: following,
            page: const FollowingPage(),
          ),
          _LinkTile(
            icon: Icons.notifications_none_rounded,
            title: 'Alerts',
            count: context.alerts.length,
            page: const AlertsPage(),
          ),
        ],
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  const _WeekCard(this.log);

  final ReadingLog log;

  @override
  Widget build(BuildContext context) {
    final goal = context.prefs.weeklyGoal;
    final minutes = log.minutesThisWeek;
    final days = log.lastDays(7);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ProgressRing(
                value: minutes / goal,
                size: 84,
                thickness: 9,
                child: Text(
                  '${minutes.round()}',
                  style: context.text.headlineSmall,
                ),
              ),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      minutes >= goal
                          ? 'Weekly goal reached'
                          : '${goal - minutes.round()} min to your goal',
                      style: context.text.titleLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${minutes.round()} of $goal minutes in the last 7 days',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Gap.sm),
                    Pill(
                      '${log.streak}-day streak',
                      icon: Icons.local_fire_department_rounded,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          BarChart(
            height: 120,
            highlight: 6,
            points: [
              for (final day in days)
                ChartPoint(Fmt.pattern('E', day), log.minutesOn(day)),
            ],
            format: (v) => v == 0 ? '' : '${v.round()}m',
          ),
        ],
      ),
    );
  }
}

class _SectionMix extends StatelessWidget {
  const _SectionMix(this.log);

  final ReadingLog log;

  @override
  Widget build(BuildContext context) {
    final mix = log.sectionMix();
    final total = mix.values.fold<int>(0, (a, b) => a + b);
    final blind = log.blindSpots.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const RuledHeader('Your news diet'),
        if (total == 0)
          const Text('Finish a story to see which sections you read most.')
        else
          Row(
            children: [
              DonutChart(
                size: 132,
                thickness: 18,
                center: Text('$total\nread', textAlign: TextAlign.center),
                points: [
                  for (final MapEntry(:key, :value) in mix.entries)
                    ChartPoint(
                      key.label,
                      value.toDouble(),
                      color: key.tint(context),
                    ),
                ],
              ),
              const SizedBox(width: Gap.xl),
              Expanded(
                child: Column(
                  children: [
                    for (final MapEntry(:key, :value) in mix.entries)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              color: key.tint(context),
                            ),
                            const SizedBox(width: Gap.sm),
                            Expanded(child: Text(key.label)),
                            Text('$value', style: context.text.labelLarge),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        if (blind != null) ...[
          const SizedBox(height: Gap.lg),
          AppCard(
            padding: const EdgeInsets.all(Gap.md),
            onTap: () => context.push<void>(
              TopicPage(kind: FollowKind.section, topic: blind.name),
            ),
            child: Row(
              children: [
                Icon(blind.icon, color: blind.tint(context)),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Text(
                    'You have not finished a ${blind.label} story this week. '
                    'Take a look?',
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.count,
    required this.page,
  });

  final IconData icon;
  final String title;
  final int count;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(title),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$count', style: context.text.labelLarge),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
    onTap: () => context.push<void>(page),
  );
}
