import 'package:salonly/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/rewards.dart';
import '../../domain/visit.dart';
import '../salon.dart';
import '../widgets/visit_card.dart';

/// Front desk payment with a tip.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.visit});

  final Visit visit;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int _tipPercent = 15;

  int get _tip => (widget.visit.subtotal * _tipPercent / 100).round();

  void _finish(Tier tier) {
    final visit = widget.visit;
    final paid = visit.dueCents + _tip;
    context
      ..saveVisit(
        visit
            .copyWith(
              status: VisitStatus.completed,
              tipCents: _tip,
              pointsEarned: pointsFor(visit, tier),
            )
            .logged(DateTime.now(), 'Paid ${money(paid)}', byStaff: true),
        '${money(paid)} paid',
        undoTo: visit,
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final visit = widget.visit;
    final tier = tierFor(
      spentLastYear(
        salon.visits.where((v) => v.clientId == visit.clientId).toList(),
        DateTime.now(),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Take payment')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton(
            onPressed: () => _finish(tier),
            child: Text('Mark ${money(visit.dueCents + _tip)} as paid'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Avatar(salon.clientName(visit.clientId), size: 52),
            title: Text(
              salon.clientName(visit.clientId),
              style: context.text.titleLarge,
            ),
            subtitle: Text(
              '${tier.label} member · earns ${pointsFor(visit, tier)} points',
            ),
          ),
          const SectionHeader('Tip'),
          ChoiceChips<int>(
            values: const [0, 10, 15, 20, 25],
            selected: _tipPercent,
            labelOf: (p) => p == 0 ? 'No tip' : '$p%',
            onSelected: (p) => setState(() => _tipPercent = p),
          ),
          const SectionHeader('Bill'),
          AppCard(
            child: Column(
              children: [
                for (final l in visit.lines) AmountRow(l.name, money(l.cents)),
                if (visit.rewardCents > 0)
                  AmountRow('Points reward', '-${money(visit.rewardCents)}'),
                if (visit.giftCents > 0)
                  AmountRow('Gift card', '-${money(visit.giftCents)}'),
                AmountRow('Tip', money(_tip)),
                const Divider(height: 20),
                AmountRow('Total', money(visit.dueCents + _tip), strong: true),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            'Take the payment on your card terminal or in cash first. This '
            'records it.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
