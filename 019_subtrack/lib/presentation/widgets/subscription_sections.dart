import 'package:subtrack/core/core.dart';

import '../../domain/subscription.dart';
import '../../domain/wallet.dart';
import '../pages/cards_page.dart';
import '../pages/person_page.dart';
import '../tracker.dart';
import 'kit.dart';
import 'price_form.dart';

class PlanCard extends StatelessWidget {
  const PlanCard({super.key, required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    final now = DateTime.now();
    final next = s.nextCharge(now);
    final card = context
        .watchAll<PaymentCard>()
        .where((c) => c.id == s.cardId)
        .firstOrNull;
    final people = context
        .watchAll<Person>()
        .where((p) => s.sharedWith.contains(p.id))
        .toList();
    final by = s.isActive && s.noticeDays > 0 ? s.cancelBy(now) : null;
    return ListCard(
      children: [
        InfoRow(
          label: 'Next charge',
          value: next == null ? 'None' : Fmt.pattern('EEE, d MMM y', next),
        ),
        if (by != null)
          InfoRow(
            label: 'Cancel before',
            value: by.isBefore(now.dateOnly)
                ? 'Notice period has begun'
                : Fmt.pattern('EEE, d MMM y', by),
            color: by.isBefore(now.dateOnly) ? context.colors.error : null,
          ),
        InfoRow(
          label: 'Paid with',
          value: card == null ? 'Not set' : '${card.label} ${card.lastDigits}',
          color: card != null && next != null && !card.worksOn(next)
              ? context.colors.error
              : null,
          onTap: () => context.push<void>(const CardsPage()),
        ),
        for (final p in people)
          InfoRow(
            label: p.name,
            value: '${context.money(s.shareOf(s.currentPrice))} each time',
            onTap: () => context.push<void>(PersonPage(id: p.id)),
          ),
        if (people.isNotEmpty)
          InfoRow(
            label: 'Your part',
            value: context.money(s.ownPart(s.currentPrice)),
          ),
        InfoRow(
          label: s.hasTrial ? 'First charge' : 'Since',
          value: Fmt.date(s.firstBilled),
        ),
        if (s.note.isNotEmpty) InfoRow(label: 'Note', value: s.note),
      ],
    );
  }
}

class UsagePicker extends StatelessWidget {
  const UsagePicker({super.key, required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final last = lastCheck(subscription.id, context.watchAll<UsageCheck>());
    return SegmentedButton<Usage>(
      showSelectedIcon: false,
      emptySelectionAllowed: true,
      segments: [
        for (final u in Usage.values)
          ButtonSegment(value: u, label: Text(u.label, maxLines: 1)),
      ],
      selected: {?last?.usage},
      onSelectionChanged: (v) {
        if (v.isEmpty) return;
        context.store<UsageCheck>().add(
          UsageCheck(
            id: newId(),
            subscriptionId: subscription.id,
            usage: v.first,
            date: DateTime.now(),
          ),
        );
      },
    );
  }
}

class PriceHistory extends StatelessWidget {
  const PriceHistory({super.key, required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    final changes = [...s.priceChanges]
      ..sort((a, b) => b.from.compareTo(a.from));
    return ListCard(
      children: [
        for (final c in changes)
          InfoRow(
            label: 'From ${Fmt.date(c.from)}',
            value: context.money(c.price),
          ),
        InfoRow(label: 'At first', value: context.money(s.price)),
        ListTile(
          leading: Icon(
            Icons.trending_up_rounded,
            color: context.colors.primary,
          ),
          title: const Text('The price changed'),
          titleTextStyle: context.text.titleSmall?.copyWith(
            color: context.colors.primary,
          ),
          onTap: () => context.sheet<void>((_) => PriceForm(subscription: s)),
        ),
      ],
    );
  }
}

class LatestCharges extends StatelessWidget {
  const LatestCharges({super.key, required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final s = subscription;
    final dates = s.chargesBetween(s.firstBilled, DateTime.now()).reversed;
    if (dates.isEmpty) return const Text('Nothing was charged yet.');
    return ListCard(
      children: [
        for (final date in dates.take(8))
          InfoRow(
            label: Fmt.pattern('EEE, d MMM y', date),
            value: context.money(s.priceOn(date)),
          ),
        if (dates.length > 8)
          InfoRow(
            label: 'Before that',
            value: '${dates.length - 8} more charges',
          ),
      ],
    );
  }
}
