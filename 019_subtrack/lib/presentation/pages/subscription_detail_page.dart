import 'package:subtrack/core/core.dart';

import '../../domain/subscription.dart';
import '../tracker.dart';
import '../widgets/kit.dart';
import '../widgets/pause_form.dart';
import '../widgets/subscription_sections.dart';
import '../widgets/subscription_tile.dart';
import 'cancel_page.dart';
import 'subscription_edit_page.dart';

class SubscriptionDetailPage extends StatelessWidget {
  const SubscriptionDetailPage({super.key, required this.id});

  final String id;

  /// Ends this plan with its paid period and starts the yearly one after it.
  void _switchToYearly(BuildContext context, Subscription s) {
    final cubit = context.store<Subscription>();
    final now = DateTime.now();
    final plan = Subscription(
      id: newId(),
      name: s.name,
      category: s.category,
      price: s.yearlyPrice!,
      cycle: BillingCycle.yearly,
      firstBilled: s.cancellation(now).ends,
      noticeDays: s.noticeDays,
      cardId: s.cardId,
      sharedWith: s.sharedWith,
      note: s.note,
    );
    cubit
      ..add(plan)
      ..update(s.cancel(now, replacedBy: plan.id));
    context.undoable('Yearly plan starts ${inDays(plan.firstBilled)}', () {
      cubit
        ..remove(plan.id)
        ..update(s);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Subscription>>();
    final s = cubit.byId(id);
    if (s == null) return const GonePage(what: 'Subscription');
    final now = DateTime.now();
    final saving = s.yearlyPlanSaving;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit subscription',
            onPressed: () =>
                context.push<void>(SubscriptionEditPage(existing: s)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete subscription',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(s, '${s.name} deleted'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: _Actions(subscription: s),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          _Header(subscription: s),
          const SizedBox(height: 18),
          Row(
            spacing: 10,
            children: [
              for (final (label, value) in [
                ('A month', context.money(s.monthlyCost)),
                ('A year', context.money(s.yearlyCost, decimals: 0)),
                ('Paid so far', context.money(s.paidUntil(now), decimals: 0)),
              ])
                Expanded(
                  child: StatTile(label: label, value: value),
                ),
            ],
          ),
          if (s.isActive && saving != null) ...[
            const SizedBox(height: 14),
            Notice(
              'The yearly plan saves ${context.money(saving, decimals: 0)}. Switch at the next renewal.',
              icon: Icons.savings_outlined,
              onTap: () => _switchToYearly(context, s),
            ),
          ],
          const SectionHeader('Plan'),
          PlanCard(subscription: s),
          if (s.isActive && !s.inTrial(now)) ...[
            const SectionHeader('How much do you use it?'),
            UsagePicker(subscription: s),
          ],
          const SectionHeader('Price history'),
          PriceHistory(subscription: s),
          const SectionHeader('Latest charges'),
          LatestCharges(subscription: s),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    return Row(
      spacing: 16,
      children: [
        ServiceArt(name: s.name, category: s.category, size: 76),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.name, style: context.text.titleLarge),
              Text(
                '${context.money(s.currentPrice)} ${s.cycle.label.toLowerCase()}',
                style: context.text.bodyLarge,
              ),
              const SizedBox(height: 6),
              Pill(
                statusText(s),
                color: s.isActive ? null : context.colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    final cubit = context.store<Subscription>();
    void resume() {
      cubit.update(s.resume(DateTime.now()));
      context.undoable('${s.name} is active again', () => cubit.update(s));
    }

    return BottomBar(
      child: switch (s.state) {
        SubscriptionStatus.active => Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    context.sheet<void>((_) => PauseForm(subscription: s)),
                child: const Text('Pause'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () =>
                    context.push<void>(CancelPage(subscription: s)),
                child: const Text('Cancel it'),
              ),
            ),
          ],
        ),
        SubscriptionStatus.paused => FilledButton(
          onPressed: resume,
          child: const Text('Resume'),
        ),
        SubscriptionStatus.cancelled => FilledButton(
          onPressed: resume,
          child: const Text('Subscribe again'),
        ),
      },
    );
  }
}
