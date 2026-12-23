import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/insights.dart';
import '../../domain/money.dart';
import '../pots.dart';
import '../widgets/kit.dart';
import '../widgets/pot_jar.dart';
import 'activity_page.dart';
import 'goal_detail_page.dart';
import 'goal_edit_page.dart';
import 'inbox_page.dart';
import 'finished_page.dart';
import 'settings.dart';
import 'share_out_page.dart';

class PotsPage extends StatelessWidget {
  const PotsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final news = context.watchAlerts().length;
    void create() => context.push<void>(const GoalEditPage());
    return Scaffold(
      appBar: AppBar(
        title: const Text('GoalPot'),
        actions: [
          IconButton(
            tooltip: 'Activity',
            onPressed: () => context.push<void>(const ActivityPage()),
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'News',
            onPressed: () => context.push<void>(const InboxPage()),
            icon: Badge.count(
              count: news,
              isLabelVisible: news > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const PotSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_pot',
        onPressed: create,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New pot'),
      ),
      body: CollectionView<Goal>(
        empty: EmptyState(
          icon: Icons.savings_outlined,
          title: 'No pots yet',
          message: 'Start one for something you want.',
          actionLabel: 'Start a pot',
          onAction: create,
        ),
        builder: (context, _) {
          final all = context.watchPots();
          final pots = all.where((p) => p.goal.isActive).toList();
          final finished = all.length - pots.length;
          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                sliver: SliverToBoxAdapter(child: _SavedPanel(pots: pots)),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: 212,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                  itemCount: pots.length,
                  itemBuilder: (context, i) => _PotCard(progress: pots[i]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
                sliver: SliverToBoxAdapter(
                  child: finished == 0
                      ? null
                      : Notice(
                          finished == 1
                              ? 'One dream you already made come true'
                              : '$finished dreams you already made come true',
                          icon: Icons.emoji_events_outlined,
                          onTap: () => context.push<void>(const FinishedPage()),
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SavedPanel extends StatelessWidget {
  const _SavedPanel({required this.pots});

  final List<GoalProgress> pots;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final entries = context.watchAll<Entry>();
    final saved = sumMoney(pots.map((p) => p.saved));
    final month = monthlySavings(entries, now, count: 1).single.$2;
    final target = context.prefs.monthlyTarget;
    final streak = savingStreak(entries, now);
    const white = Colors.white;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7C3AED), Color(0xFF5B21B6)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'In your pots',
                  style: context.text.bodyMedium?.copyWith(color: white),
                ),
              ),
              if (streak > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    spacing: 4,
                    children: [
                      const Icon(
                        Icons.local_fire_department_rounded,
                        size: 15,
                        color: Color(0xFF2E1065),
                      ),
                      Text(
                        '$streak week streak',
                        style: context.text.labelMedium?.copyWith(
                          color: const Color(0xFF2E1065),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          FittedBox(
            child: Text(
              context.money(saved),
              style: context.text.displaySmall?.copyWith(color: white),
            ),
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: target <= 0 ? 0 : (month / target).clamp(0.0, 1.0),
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFFFBBF24),
            backgroundColor: white.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${context.money(month, decimals: 0)} of ${context.money(target, decimals: 0)} in ${Fmt.pattern('MMMM', now)}',
                  style: context.text.bodySmall?.copyWith(color: white),
                ),
              ),
              Material(
                color: white,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => context.push<void>(const ShareOutPage()),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Text(
                      'Share out money',
                      style: context.text.labelLarge?.copyWith(
                        color: const Color(0xFF5B21B6),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PotCard extends StatelessWidget {
  const _PotCard({required this.progress});

  final GoalProgress progress;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final tone = potTone(context, p.goal);
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => context.push<void>(GoalDetailPage(id: p.goal.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PotJar(progress: p, height: 92),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Fmt.percent(p.ratio),
                    style: context.text.titleMedium?.copyWith(color: tone),
                  ),
                  if (!p.isOnTrack)
                    Icon(
                      Icons.schedule_rounded,
                      size: 18,
                      color: context.colors.error,
                      semanticLabel: 'Behind plan',
                    )
                  else if (p.goal.members.isNotEmpty)
                    Icon(
                      Icons.group_rounded,
                      size: 18,
                      color: context.colors.onSurfaceVariant,
                      semanticLabel: 'Shared',
                    ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Text(
            p.goal.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          const SizedBox(height: 2),
          FittedBox(
            child: Text(
              '${context.money(p.saved, decimals: 0)} of ${context.money(p.goal.target, decimals: 0)}',
              style: context.text.bodyMedium,
            ),
          ),
          Text(
            p.isComplete ? 'Ready to enjoy' : timeLeft(p.goal.deadline),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
