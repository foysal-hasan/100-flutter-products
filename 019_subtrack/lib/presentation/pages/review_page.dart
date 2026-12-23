import 'package:subtrack/core/core.dart';

import '../../domain/money.dart';
import '../../domain/subscription.dart';
import '../../domain/wallet.dart';
import '../tracker.dart';
import '../widgets/glow_panel.dart';
import '../widgets/kit.dart';
import '../widgets/subscription_tile.dart';

/// Goes through subscriptions one at a time, then lists possible savings.
class ReviewPage extends StatelessWidget {
  const ReviewPage({super.key});

  void _rate(BuildContext context, Subscription s, Usage usage) {
    final cubit = context.store<UsageCheck>();
    final check = UsageCheck(
      id: newId(),
      subscriptionId: s.id,
      usage: usage,
      date: DateTime.now(),
    );
    cubit.add(check);
    context.undoable(
      '${s.name}: ${usage.label.toLowerCase()}',
      () => cubit.remove(check.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final items = context.watchAll<Subscription>();
    final checks = context.watchAll<UsageCheck>();
    final queue = needsReview(items, checks, now);
    final idle = unused(items, checks);
    final yearly =
        items.where((s) => s.isActive && s.yearlyPlanSaving != null).toList()
          ..sort((a, b) => b.yearlyPlanSaving!.compareTo(a.yearlyPlanSaving!));
    final possible = sumMoney([
      ...idle.map((s) => s.yearlyCost),
      ...yearly.where((s) => !idle.contains(s)).map((s) => s.yearlyPlanSaving!),
    ]);
    return Scaffold(
      appBar: AppBar(title: const Text('Check up')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          GlowPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'You could save',
                  style: context.text.bodyMedium?.copyWith(color: Colors.white),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    child: Text(
                      '${context.money(possible, decimals: 0)} a year',
                      style: context.text.headlineMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (queue.isNotEmpty) ...[
            SectionHeader(
              queue.length == 1 ? 'Last question' : '${queue.length} questions',
            ),
            _Question(
              subscription: queue.first,
              onAnswer: (usage) => _rate(context, queue.first, usage),
            ),
          ] else ...[
            const SizedBox(height: 14),
            const Notice(
              'All rated. You are asked again after two months.',
              icon: Icons.verified_outlined,
            ),
          ],
          if (idle.isNotEmpty) ...[
            const SectionHeader('Hardly used'),
            ListCard(
              indent: 72,
              children: [
                for (final s in idle)
                  SubscriptionTile(
                    subscription: s,
                    caption:
                        'Cancelling saves ${context.money(s.yearlyCost, decimals: 0)} a year',
                  ),
              ],
            ),
          ],
          if (yearly.isNotEmpty) ...[
            const SectionHeader('Cheaper as a yearly plan'),
            ListCard(
              indent: 72,
              children: [
                for (final s in yearly)
                  SubscriptionTile(
                    subscription: s,
                    caption:
                        'Saves ${context.money(s.yearlyPlanSaving!)} a year',
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({required this.subscription, required this.onAnswer});

  final Subscription subscription;
  final ValueChanged<Usage> onAnswer;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        spacing: 14,
        children: [
          Row(
            spacing: 14,
            children: [
              ServiceArt(name: s.name, category: s.category, size: 56),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Do you use ${s.name}?',
                      style: context.text.titleMedium,
                    ),
                    Text(
                      '${context.money(s.yearlyCost, decimals: 0)} a year',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              for (final usage in Usage.values)
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    ),
                    onPressed: () => onAnswer(usage),
                    child: FittedBox(child: Text(usage.label)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
