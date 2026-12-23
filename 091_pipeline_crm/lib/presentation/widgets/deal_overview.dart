import 'package:pipeline_crm/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/deal.dart';
import '../../domain/deal_health.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/activity_form_page.dart';
import 'activity_tile.dart';
import 'deal_card.dart';
import 'lookups.dart';
import 'people_tiles.dart';
import 'stage_color.dart';

class DealOverview extends StatelessWidget {
  const DealOverview(this.deal, {super.key});

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final activities = context.watch<CollectionCubit<Activity>>().items;
    final open =
        activities.where((a) => a.dealId == deal.id && !a.done).toList()
          ..sort((a, b) => a.due.compareTo(b.due));
    final issues = healthIssues(deal, activities, now);
    final contact = context.contact(deal.contactId);
    final canEdit = context.access.canEdit(deal);
    void plan() => context.push<void>(ActivityFormPage(dealId: deal.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (issues.isNotEmpty) ...[
          const SizedBox(height: 16),
          _IssueBanner(deal: deal, issues: issues),
        ],
        SectionHeader(
          'Next steps',
          actionLabel: canEdit && deal.stage.isOpen ? 'Plan activity' : null,
          onAction: plan,
        ),
        if (open.isEmpty)
          AppCard(
            child: Text(
              deal.stage.isOpen
                  ? 'Nothing planned. Deals with a next step close more often.'
                  : 'Nothing left to do on this deal.',
              style: context.text.bodyMedium,
            ),
          )
        else
          RowGroup(
            children: [for (final a in open) ActivityTile(a, showDeal: false)],
          ),
        if (contact != null) ...[
          const SectionHeader('Contact'),
          RowGroup(children: [ContactTile(contact)]),
        ],
        const SectionHeader('Details'),
        RowGroup(
          children: [
            DetailRow('Owner', context.memberName(deal.ownerId)),
            DetailRow('Source', deal.source.label),
            DetailRow('Created', Fmt.date(deal.createdAt)),
            DetailRow('Last contact', Fmt.date(deal.lastTouch)),
            if (deal.cycleDays case final days?)
              DetailRow('Sales cycle', '$days days')
            else
              DetailRow('Weighted value', context.money(deal.weightedValue)),
          ],
        ),
      ],
    );
  }
}

class _IssueBanner extends StatelessWidget {
  const _IssueBanner({required this.deal, required this.issues});

  final Deal deal;
  final List<HealthIssue> issues;

  String _advice(HealthIssue issue) => switch (issue) {
    HealthIssue.pastClose =>
      'The close date passed on ${Fmt.dayMonth(deal.closeDate)}. Set a new one or close the deal.',
    HealthIssue.idle =>
      'No contact for ${deal.idleDays(DateTime.now())} days. ${deal.stage.label} deals should not wait longer than ${deal.stage.idleLimit}.',
    HealthIssue.noNextStep => 'No next step is planned.',
  };

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: issues.first.color.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      spacing: 8,
      children: [
        for (final issue in issues)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Icon(issue.icon, size: 20, color: issue.color),
              Expanded(
                child: Text(_advice(issue), style: context.text.bodyMedium),
              ),
            ],
          ),
      ],
    ),
  );
}

class DetailRow extends StatelessWidget {
  const DetailRow(this.label, this.value, {super.key, this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      spacing: 12,
      children: [
        Text(
          label,
          style: context.text.bodyMedium?.copyWith(
            color: strong ? null : context.colors.onSurfaceVariant,
            fontWeight: strong ? FontWeight.w700 : null,
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: strong
                ? context.text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  )
                : context.text.titleSmall,
          ),
        ),
      ],
    ),
  );
}
