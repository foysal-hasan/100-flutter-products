import 'package:pipeline_crm/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/deal.dart';
import '../../domain/deal_health.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';
import '../pages/deal_detail_page.dart';
import 'lookups.dart';
import 'stage_color.dart';
import 'tone_pill.dart';

/// Board card with owner, health and a one-tap move to the next stage.
class DealCard extends StatelessWidget {
  const DealCard(this.deal, {super.key});

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final issues = healthIssues(
      deal,
      context.watch<CollectionCubit<Activity>>().items,
      now,
    );
    final next = deal.stage.next;
    final canMove = next != null && next.isOpen && context.access.canEdit(deal);
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      onTap: () => context.push<void>(DealDetailPage(dealId: deal.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  deal.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
              ),
              Avatar(context.memberName(deal.ownerId), size: 26),
            ],
          ),
          Text(
            context.company(deal.companyId)?.name ?? 'No company',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(context.money(deal.value), style: context.text.titleLarge),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  deal.stage.isOpen
                      ? 'Closes ${Fmt.dayMonth(deal.closeDate)}'
                      : 'Closed ${Fmt.dayMonth(deal.closedAt ?? deal.closeDate)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: deal.isPastClose(now)
                        ? context.colors.error
                        : context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              if (canMove)
                IconButton.filledTonal(
                  tooltip: 'Move to ${next.label}',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  onPressed: () {
                    final desk = SalesDesk.of(context);
                    final before = deal;
                    desk.moveDeal(deal, next);
                    context.undoToast(
                      'Moved to ${next.label}',
                      () => desk.saveDeal(before),
                    );
                  },
                ),
            ],
          ),
          if (issues.isNotEmpty) ...[
            const SizedBox(height: 8),
            IssuePills(issues, deal: deal),
          ],
        ],
      ),
    );
  }
}

class IssuePills extends StatelessWidget {
  const IssuePills(this.issues, {super.key, required this.deal});

  final List<HealthIssue> issues;
  final Deal deal;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final issue in issues)
        TonePill(
          issue == HealthIssue.idle
              ? 'Idle ${deal.idleDays(DateTime.now())} days'
              : issue.label,
          icon: issue.icon,
          color: issue.color,
        ),
    ],
  );
}

/// Compact list row used on company, contact, search and risk lists.
class DealRow extends StatelessWidget {
  const DealRow(this.deal, {super.key, this.issues = const []});

  final Deal deal;
  final List<HealthIssue> issues;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(DealDetailPage(dealId: deal.id)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Container(
            width: 4,
            height: 38,
            decoration: BoxDecoration(
              color: deal.stage.color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deal.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${deal.stage.label} · ${context.company(deal.companyId)?.name ?? 'No company'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (issues.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  IssuePills(issues, deal: deal),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(context.money(deal.value), style: context.text.titleSmall),
              const SizedBox(height: 2),
              Text(
                Fmt.dayMonth(deal.closedAt ?? deal.closeDate),
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Card of rows separated by hairlines.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Divider(),
          child,
        ],
      ],
    ),
  );
}
