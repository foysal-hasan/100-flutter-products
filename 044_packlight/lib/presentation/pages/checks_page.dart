import 'package:packlight/core/core.dart';

import '../../domain/checks.dart';
import '../../domain/trip.dart';
import '../pack_context.dart';
import 'bag_page.dart';

/// Airport check: weight, liquids, batteries and blades.
class ChecksPage extends StatelessWidget {
  const ChecksPage({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final trip = context.watchTrip(tripId);
    if (trip == null) return const Scaffold();
    final issues = checkTrip(trip);
    final kinds = {for (final i in issues) i.kind};
    final liquids = [
      for (final bag in trip.luggage.where((l) => l.kind.isCabin))
        ...trip.itemsIn(bag.id).where((i) => i.isLiquid),
    ];
    final volume = liquids.fold(
      0,
      (sum, i) => sum + i.millilitres * i.quantity,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Airport check')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          _Verdict(issues.length),
          const SizedBox(height: 16),
          for (final issue in issues) _IssueCard(trip: trip, issue: issue),
          const SectionHeader('Cabin liquids'),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$volume ml of $cabinLiquidTotal ml',
                        style: context.text.titleMedium,
                      ),
                    ),
                    Text(plural(liquids.length, 'container')),
                  ],
                ),
                LinearProgressIndicator(
                  value: (volume / cabinLiquidTotal).clamp(0.0, 1.0),
                  minHeight: 9,
                  color: ItemCategory.toiletries.color,
                  backgroundColor: ItemCategory.toiletries.color.withValues(
                    alpha: 0.14,
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
                if (liquids.isNotEmpty)
                  Text(
                    liquids
                        .map((i) => '${i.name} ${i.millilitres} ml')
                        .join(', '),
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SectionHeader('Checked'),
          for (final (kind, label) in const [
            (IssueKind.overweight, 'Every bag is within its allowance'),
            (IssueKind.bigLiquid, 'Cabin liquids are 100 ml or less'),
            (IssueKind.liquidTotal, 'They add up to one litre at most'),
            (IssueKind.cabinOnly, 'Batteries and valuables stay with you'),
            (IssueKind.holdOnly, 'Blades and tools are in the hold'),
            (IssueKind.noBag, 'Everything has a bag'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Icon(
                    kinds.contains(kind)
                        ? Icons.cancel_rounded
                        : Icons.check_circle_rounded,
                    color: kinds.contains(kind)
                        ? context.colors.error
                        : context.colors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(label, style: context.text.bodyLarge)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Verdict extends StatelessWidget {
  const _Verdict(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final isGood = count == 0;
    final color = isGood ? context.colors.primary : context.colors.error;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isGood ? Icons.verified_user_rounded : Icons.gpp_maybe_rounded,
            size: 44,
            color: Colors.white,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              isGood
                  ? 'You would walk right through'
                  : count == 1
                  ? 'One thing would stop you'
                  : '$count things would stop you',
              style: context.text.titleLarge?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _IssueCard extends StatelessWidget {
  const _IssueCard({required this.trip, required this.issue});

  final Trip trip;
  final Issue issue;

  String _names() => issue.items.map((i) => i.name).join(', ');

  @override
  Widget build(BuildContext context) {
    final fixed = fixIssue(trip, issue);
    final (title, body, action) = switch (issue.kind) {
      IssueKind.overweight => (
        '${issue.bag!.name} is too heavy',
        '${context.unit.large(issue.excessGrams)} over the allowance of '
            '${context.unit.large(issue.bag!.limitGrams)}.',
        'Spread the weight',
      ),
      IssueKind.bigLiquid => (
        'Liquids over 100 ml',
        '${_names()} in ${issue.bag!.name}. Decant or check it in.',
        'Move to the hold',
      ),
      IssueKind.liquidTotal => (
        'Too many liquids',
        'Your cabin bags hold more than one litre in total.',
        'Move to the hold',
      ),
      IssueKind.cabinOnly => (
        'Keep these with you',
        '${_names()} must not go in checked luggage.',
        'Move to the cabin',
      ),
      IssueKind.holdOnly => (
        'Not allowed in the cabin',
        '${_names()} in ${issue.bag!.name}.',
        'Move to the hold',
      ),
      IssueKind.noBag => ('No bag assigned', _names(), 'Put in the first bag'),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.titleMedium),
            const SizedBox(height: 4),
            Text(body, style: context.text.bodyLarge),
            const SizedBox(height: 14),
            if (fixed != null)
              FilledButton.tonal(
                onPressed: () => context.applyFix(trip, fixed, 'Fixed'),
                child: Text(action),
              )
            else if (issue.bag != null)
              OutlinedButton(
                onPressed: () => context.push<void>(
                  BagPage(tripId: trip.id, bagId: issue.bag!.id),
                ),
                child: const Text('Open the bag'),
              )
            else
              const Text('Take something out or add a checked bag.'),
          ],
        ),
      ),
    );
  }
}
