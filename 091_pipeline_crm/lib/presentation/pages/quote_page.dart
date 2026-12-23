import 'package:pipeline_crm/core/core.dart';

import '../../domain/quote.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';
import '../widgets/deal_card.dart';
import '../widgets/form_fields.dart';
import '../widgets/lookups.dart';
import '../widgets/quote_totals.dart';
import '../widgets/stage_color.dart';
import 'quote_builder_page.dart';
import '../widgets/tone_pill.dart';

class QuotePage extends StatelessWidget {
  const QuotePage({super.key, required this.quoteId});

  final String quoteId;

  @override
  Widget build(BuildContext context) {
    final quote = context.watch<CollectionCubit<Quote>>().byId(quoteId);
    if (quote == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.request_quote_outlined,
          title: 'Quote not found',
        ),
      );
    }
    final deal = context.deal(quote.dealId);
    final company = deal == null ? null : context.company(deal.companyId);
    final contact = deal == null ? null : context.contact(deal.contactId);
    final canEdit = deal != null && context.access.canEdit(deal);
    final expired = quote.isExpired(DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: Text(quote.number),
        actions: [
          if (canEdit && quote.isEditable)
            IconButton(
              tooltip: 'Edit quote',
              onPressed: () => context.push<void>(
                QuoteBuilderPage(dealId: quote.dealId, quote: quote),
              ),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Quote for',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    TonePill(
                      expired ? 'Expired' : quote.status.label,
                      color: expired
                          ? context.colors.error
                          : quote.status.color,
                    ),
                  ],
                ),
                Text(company?.name ?? '', style: context.text.titleLarge),
                if (contact != null)
                  Text(
                    '${contact.name}, ${contact.role}',
                    style: context.text.bodyMedium,
                  ),
                const Divider(height: 28),
                Row(
                  children: [
                    _Fact('Issued', Fmt.date(quote.createdAt)),
                    _Fact('Valid until', Fmt.date(quote.validUntil)),
                  ],
                ),
              ],
            ),
          ),
          if (deal != null) ...[
            const SectionHeader('Deal'),
            RowGroup(children: [DealRow(deal)]),
          ],
          SectionHeader('Items (${quote.lines.length})'),
          RowGroup(
            children: [
              for (final line in quote.lines)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                  title: Text(line.name, style: context.text.titleSmall),
                  subtitle: Text(
                    '${line.quantity} × ${context.cents(line.priceCents)} per ${line.unit}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  trailing: Text(
                    context.cents(line.totalCents),
                    style: context.text.titleSmall,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          QuoteTotals(quote),
          if (expired) ...[
            const SizedBox(height: 14),
            Text(
              'This quote is past its validity. Revise it to continue.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.error,
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: canEdit ? _QuoteActions(quote) : null,
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        Text(value, style: context.text.titleSmall),
      ],
    ),
  );
}

class _QuoteActions extends StatelessWidget {
  const _QuoteActions(this.quote);

  final Quote quote;

  static String _label(QuoteStatus next) => switch (next) {
    QuoteStatus.pending => 'Request approval',
    QuoteStatus.approved => 'Approve',
    QuoteStatus.sent => 'Mark as sent',
    QuoteStatus.accepted => 'Mark accepted',
    _ => next.label,
  };

  @override
  Widget build(BuildContext context) {
    final desk = SalesDesk.of(context);
    final now = DateTime.now();
    final canApprove = context.access.isManager;
    final next = quote.nextStatus(now, canApprove: canApprove);
    if (quote.status == QuoteStatus.accepted) return const SizedBox.shrink();
    final canRevise = quote.status != QuoteStatus.draft;
    return BottomBar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (next == null && quote.status == QuoteStatus.pending)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                'Waiting for a sales manager to approve ${quote.discount.toStringAsFixed(0)}%',
                textAlign: TextAlign.center,
                style: context.text.bodyMedium,
              ),
            ),
          Row(
            spacing: 12,
            children: [
              if (quote.status == QuoteStatus.sent && next != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        desk.setQuoteStatus(quote, QuoteStatus.declined),
                    child: const Text('Declined'),
                  ),
                )
              else if (canRevise || next == null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final draft = quote.copyWith(status: QuoteStatus.draft);
                      await desk.setQuoteStatus(quote, QuoteStatus.draft);
                      if (!context.mounted) return;
                      context.push<void>(
                        QuoteBuilderPage(dealId: quote.dealId, quote: draft),
                      );
                    },
                    child: const Text('Revise'),
                  ),
                ),
              if (next != null)
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      desk.setQuoteStatus(quote, next);
                      if (next == QuoteStatus.accepted) {
                        context.toast('Quote accepted, deal won');
                      }
                    },
                    child: Text(_label(next)),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
