import 'package:pipeline_crm/core/core.dart';

import '../../domain/deal.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';
import '../pages/company_page.dart';
import 'lookups.dart';
import 'stage_color.dart';
import 'tone_pill.dart';

/// Title, value and the tappable stage track.
class DealHeader extends StatelessWidget {
  const DealHeader(this.deal, {super.key});

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final company = context.company(deal.companyId);
    final now = DateTime.now();
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (company != null)
          InkWell(
            onTap: () => context.push<void>(CompanyPage(companyId: company.id)),
            child: Text(
              company.name,
              style: context.text.labelLarge?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
        const SizedBox(height: 2),
        Text(deal.title, style: context.text.headlineSmall),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  context.money(deal.value),
                  style: context.text.displaySmall,
                ),
              ),
            ),
            TonePill(deal.stage.label, color: deal.stage.color),
          ],
        ),
        const SizedBox(height: 4),
        Text(switch (deal.stage) {
          DealStage.won =>
            'Won on ${Fmt.date(deal.closedAt ?? deal.closeDate)}',
          DealStage.lost =>
            'Lost on ${Fmt.date(deal.closedAt ?? deal.closeDate)}: ${deal.lossReason?.label.toLowerCase() ?? 'no reason given'}',
          _ =>
            '${Fmt.percent(deal.stage.probability)} likely · ${deal.isPastClose(now) ? 'was due' : 'closes'} ${Fmt.date(deal.closeDate)}',
        }, style: muted),
        if (deal.stage.isOpen) ...[
          const SizedBox(height: 18),
          _StageTrack(deal),
        ],
      ],
    );
  }
}

class _StageTrack extends StatelessWidget {
  const _StageTrack(this.deal);

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final canEdit = context.access.canEdit(deal);
    return Row(
      spacing: 6,
      children: [
        for (final stage in DealStage.open)
          Expanded(
            child: Semantics(
              button: canEdit,
              selected: stage == deal.stage,
              child: InkWell(
                onTap: canEdit
                    ? () => SalesDesk.of(context).moveDeal(deal, stage)
                    : null,
                child: Column(
                  spacing: 6,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 8,
                      decoration: BoxDecoration(
                        color: stage.index <= deal.stage.index
                            ? deal.stage.color
                            : context.colors.outlineVariant,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    FittedBox(
                      child: Text(
                        stage.label,
                        style: context.text.labelMedium?.copyWith(
                          fontWeight: stage == deal.stage
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: stage == deal.stage
                              ? context.colors.onSurface
                              : context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
