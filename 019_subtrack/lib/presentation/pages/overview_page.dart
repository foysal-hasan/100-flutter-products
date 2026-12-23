import 'package:subtrack/core/core.dart';

import '../../domain/money.dart';
import '../../domain/spending.dart';
import '../../domain/subscription.dart';
import '../tracker.dart';
import '../widgets/glow_panel.dart';
import '../widgets/kit.dart';
import '../widgets/nudges.dart';
import '../widgets/subscription_tile.dart';
import 'alerts_page.dart';
import 'catalogue_page.dart';
import 'settings.dart';
import 'subscription_detail_page.dart';

class OverviewPage extends StatelessWidget {
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final alerts = context.watchAlerts().length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SubTrack'),
        actions: [
          IconButton(
            tooltip: 'Alerts',
            onPressed: () => context.push<void>(const AlertsPage()),
            icon: Badge.count(
              count: alerts,
              isLabelVisible: alerts > 0,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const TrackerSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: CollectionView<Subscription>(
        empty: EmptyState(
          icon: Icons.layers_outlined,
          title: 'Nothing tracked yet',
          message: 'Add the services you pay for and see what they cost.',
          actionLabel: 'Add a subscription',
          onAction: () => context.push<void>(const CataloguePage()),
        ),
        builder: (context, subscriptions) {
          final now = DateTime.now();
          final trials = subscriptions.where((s) => s.inTrial(now)).toList()
            ..sort((a, b) => a.firstBilled.compareTo(b.firstBilled));
          final upcoming = chargesBetween(
            subscriptions,
            now,
            DateTime(now.year, now.month, now.day + 14),
          ).where((c) => !c.subscription.inTrial(now)).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              _MonthPanel(subscriptions: subscriptions),
              const SizedBox(height: 14),
              const Nudges(),
              if (upcoming.isNotEmpty) ...[
                const SectionHeader('Next two weeks'),
                SizedBox(
                  height: 148,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    itemCount: upcoming.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, i) => _ChargeCard(charge: upcoming[i]),
                  ),
                ),
              ],
              if (trials.isNotEmpty) ...[
                const SectionHeader('Free trials'),
                ListCard(
                  indent: 72,
                  children: [
                    for (final s in trials)
                      SubscriptionTile(
                        subscription: s,
                        caption: 'First charge ${inDays(s.firstBilled)}',
                      ),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _MonthPanel extends StatelessWidget {
  const _MonthPanel({required this.subscriptions});

  final List<Subscription> subscriptions;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final average = ownMonthlyTotal(subscriptions);
    final charges = chargesIn(subscriptions, now);
    final left = sumMoney(
      charges.where((c) => !c.date.isBefore(now.dateOnly)).map((c) => c.amount),
    );
    final total = sumMoney(charges.map((c) => c.amount));
    final limit = context.prefs.monthlyLimit;
    final active = subscriptions.where((s) => s.isActive).length;
    const white = Colors.white;
    return GlowPanel(
      onTap: () => AppShell.goTo(context, 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'You pay on average',
            style: context.text.bodyMedium?.copyWith(color: white),
          ),
          FittedBox(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  context.money(average),
                  style: context.text.displaySmall?.copyWith(color: white),
                ),
                Text(
                  ' a month',
                  style: context.text.titleMedium?.copyWith(color: white),
                ),
              ],
            ),
          ),
          if (limit > 0) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (average / limit).clamp(0.0, 1.0),
              minHeight: 7,
              borderRadius: BorderRadius.circular(7),
              color: white,
              backgroundColor: white.withValues(alpha: 0.25),
            ),
            const SizedBox(height: 6),
            Text(
              average > limit
                  ? '${context.money(average - limit)} over your ${context.money(limit, decimals: 0)} limit'
                  : '${context.money(limit - average)} below your ${context.money(limit, decimals: 0)} limit',
              style: context.text.bodySmall?.copyWith(color: white),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (label, value) in [
                ('Still due', context.money(left, decimals: 0)),
                (
                  'All of ${Fmt.pattern('MMM', now)}',
                  context.money(total, decimals: 0),
                ),
                ('Active', '$active'),
              ])
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        value,
                        style: context.text.titleMedium?.copyWith(color: white),
                      ),
                      Text(
                        label,
                        style: context.text.bodySmall?.copyWith(color: white),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChargeCard extends StatelessWidget {
  const _ChargeCard({required this.charge});

  final Charge charge;

  @override
  Widget build(BuildContext context) {
    final s = charge.subscription;
    return SizedBox(
      width: 132,
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(SubscriptionDetailPage(id: s.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ServiceArt(name: s.name, category: s.category, size: 40),
            const Spacer(),
            Text(
              s.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
            Text(context.money(charge.amount), style: context.text.bodyMedium),
            Text(
              inDays(charge.date).replaceFirst('on ', ''),
              style: context.text.labelMedium?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
