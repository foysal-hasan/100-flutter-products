import 'package:pipeline_crm/core/core.dart';

import '../../domain/deal.dart';
import '../../domain/quote.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/quote_builder_page.dart';
import '../pages/quote_page.dart';
import 'deal_card.dart';
import 'lookups.dart';
import 'stage_color.dart';
import 'tone_pill.dart';

class DealQuotes extends StatelessWidget {
  const DealQuotes(this.deal, {super.key});

  final Deal deal;

  @override
  Widget build(BuildContext context) {
    final quotes = context
        .watch<CollectionCubit<Quote>>()
        .items
        .where((q) => q.dealId == deal.id)
        .toList();
    final canCreate = context.access.canEdit(deal) && deal.stage.isOpen;
    void create() => context.push<void>(QuoteBuilderPage(dealId: deal.id));
    if (quotes.isEmpty) {
      return EmptyState(
        icon: Icons.request_quote_outlined,
        title: 'No quotes yet',
        message: 'Build one from the price list in a minute.',
        actionLabel: canCreate ? 'Create quote' : null,
        onAction: create,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        RowGroup(children: [for (final q in quotes) QuoteTile(q)]),
        if (canCreate) ...[
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: create,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create quote'),
          ),
        ],
      ],
    );
  }
}

class QuoteTile extends StatelessWidget {
  const QuoteTile(this.quote, {super.key, this.showDeal = false});

  final Quote quote;
  final bool showDeal;

  @override
  Widget build(BuildContext context) {
    final expired = quote.isExpired(DateTime.now());
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      onTap: () => context.push<void>(QuotePage(quoteId: quote.id)),
      title: Row(
        spacing: 8,
        children: [
          Text(quote.number, style: context.text.titleSmall),
          Flexible(
            child: TonePill(
              expired ? 'Expired' : quote.status.label,
              color: expired ? context.colors.error : quote.status.color,
            ),
          ),
        ],
      ),
      subtitle: Text(
        showDeal
            ? context.deal(quote.dealId)?.title ?? 'Deleted deal'
            : 'Valid until ${Fmt.date(quote.validUntil)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      trailing: Text(
        context.cents(quote.totalCents),
        style: context.text.titleSmall,
      ),
    );
  }
}
