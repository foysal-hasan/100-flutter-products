import 'package:budgetbee/core/core.dart';

import '../../domain/budget.dart';
import '../../domain/insights.dart';
import '../budget_context.dart';
import '../widgets/envelope_visuals.dart';
import '../widgets/kit.dart';
import 'envelope_detail_page.dart';

class MonthReviewPage extends StatelessWidget {
  const MonthReviewPage({super.key, required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final review = MonthReview(context.watchBook(), month);
    final budget = review.budget;
    final kept = review.kept;
    final change = review.change;
    return Scaffold(
      appBar: AppBar(title: Text('${Fmt.pattern('MMMM', month)} review')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          HoneyPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kept >= 0 ? 'You kept' : 'You spent beyond income by',
                  style: context.text.titleSmall?.copyWith(color: ink),
                ),
                FittedBox(
                  child: Text(
                    context.money(kept.abs()),
                    style: context.text.displaySmall?.copyWith(color: ink),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  budget.income <= 0
                      ? 'No income recorded this month'
                      : '${Fmt.percent(review.savingsRate)} of ${context.money(budget.income, exact: false)} income',
                  style: context.text.bodyMedium?.copyWith(color: ink),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ListCard(
            children: [
              InfoRow(label: 'Income', value: context.money(budget.income)),
              InfoRow(label: 'Assigned', value: context.money(budget.assigned)),
              InfoRow(label: 'Spent', value: context.money(budget.spent)),
              if (change != null)
                InfoRow(
                  label: 'Against the month before',
                  value:
                      '${Fmt.percent(change.abs())} ${change > 0 ? 'more' : 'less'}',
                  color: change > 0 ? context.colors.error : null,
                ),
            ],
          ),
          const SectionHeader('Went over'),
          if (review.overspent.isEmpty)
            const Notice(
              'No envelope went over this month',
              icon: Icons.verified_outlined,
            )
          else
            _StatusList(statuses: review.overspent),
          if (review.wins.isNotEmpty) ...[
            const SectionHeader('Stayed well under'),
            _StatusList(statuses: review.wins),
          ],
        ],
      ),
    );
  }
}

class _StatusList extends StatelessWidget {
  const _StatusList({required this.statuses});

  final List<EnvelopeStatus> statuses;

  @override
  Widget build(BuildContext context) => ListCard(
    indent: 70,
    children: [
      for (final s in statuses)
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
          leading: IconBadge(
            iconFor(s.envelope),
            color: toneOf(context, s.envelope),
          ),
          title: Text(s.envelope.name),
          titleTextStyle: context.text.titleSmall,
          subtitle: Text(
            '${context.money(s.spent)} of ${context.money(s.funded)}',
          ),
          trailing: Text(
            '${s.available < 0 ? '-' : '+'}${context.money(s.available.abs())}',
            style: context.text.titleSmall?.copyWith(
              color: s.available < 0 ? context.colors.error : null,
            ),
          ),
          onTap: () =>
              context.push<void>(EnvelopeDetailPage(id: s.envelope.id)),
        ),
    ],
  );
}
