import 'package:currencygo/core/core.dart';

import '../../domain/payment.dart';
import '../cubits/settings_cubit.dart';
import '../travel_context.dart';
import '../widgets/bits.dart';
import 'currency_picker_page.dart';
import 'option_form_page.dart';

IconData optionIcon(PaymentKind kind) => switch (kind) {
  PaymentKind.card => Icons.credit_card_rounded,
  PaymentKind.atm => Icons.local_atm_rounded,
  PaymentKind.cashDesk => Icons.storefront_rounded,
};

/// Ranks cards, ATMs and exchange desks for one price.
class ComparePage extends StatefulWidget {
  const ComparePage({super.key, required this.amount, required this.code});

  final double amount;
  final String code;

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  late String _code = widget.code;
  late double _amount = widget.amount <= 0 ? 100 : widget.amount;
  late final _input = TextEditingController(
    text: _amount.toStringAsFixed(_amount == _amount.roundToDouble() ? 0 : 2),
  );

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watchHome();
    context.watchCurrencies();
    final currency = context.currency(_code);
    final usual = context.watch<SettingsCubit>().state.optionId;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Best way to pay'),
        actions: [
          IconButton(
            tooltip: 'Add a way to pay',
            onPressed: () => context.push<void>(const OptionFormPage()),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: CollectionView<PaymentOption>(
        empty: EmptyState(
          icon: Icons.credit_card_off_outlined,
          title: 'No cards yet',
          message: 'Add your card and its foreign fees to compare.',
          actionLabel: 'Add a card',
          onAction: () => context.push<void>(const OptionFormPage()),
        ),
        builder: (context, options) {
          if (currency == null) return const SizedBox.shrink();
          final quotes = comparePayments(options, _amount, currency);
          final worst = quotes.last.fee;
          final saving = quotes.last.usd - quotes.first.usd;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              TextField(
                controller: _input,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: context.text.titleLarge,
                onChanged: (v) =>
                    setState(() => _amount = double.tryParse(v) ?? 0),
                decoration: InputDecoration(
                  labelText: 'Price',
                  suffixIcon: TextButton.icon(
                    iconAlignment: IconAlignment.end,
                    onPressed: () => pickCurrency(
                      context,
                      title: 'Price currency',
                      selected: _code,
                      onPicked: (v) => setState(() => _code = v),
                    ),
                    icon: const Icon(Icons.expand_more_rounded),
                    label: Text(_code),
                  ),
                ),
              ),
              const SizedBox(height: Gap.lg),
              Text(
                saving <= 0
                    ? 'Enter a price to compare.'
                    : '${quotes.first.option.name} saves you '
                          '${home.ofUsd(saving)}',
                style: context.text.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                'Worth ${home.ofUsd(quotes.first.baseUsd)} at the '
                'mid-market rate.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Gap.lg),
              for (final (i, q) in quotes.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _QuoteCard(
                    quote: q,
                    isBest: i == 0,
                    isUsual: q.option.id == usual,
                    share: worst <= 0 ? 0 : q.fee / worst,
                    total: home.ofUsd(q.usd),
                    fee: home.ofUsd(q.fee),
                  ),
                ),
              Text(
                'Decline "pay in your home currency" at terminals. It adds '
                'a hidden markup on top of these costs.',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({
    required this.quote,
    required this.isBest,
    required this.isUsual,
    required this.share,
    required this.total,
    required this.fee,
  });

  final PaymentQuote quote;
  final bool isBest;
  final bool isUsual;
  final double share;
  final String total;
  final String fee;

  @override
  Widget build(BuildContext context) {
    final tone = quote.feeRatio < 0.01
        ? context.colors.primary
        : quote.feeRatio < 0.05
        ? const Color(0xFFD97706)
        : context.colors.error;
    return AppCard(
      onTap: () => context.push<void>(OptionFormPage(existing: quote.option)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RowTile(
            padding: EdgeInsets.zero,
            leading: IconBadge(optionIcon(quote.option.kind), color: tone),
            title: quote.option.name,
            subtitle: isBest
                ? 'Cheapest'
                : isUsual
                ? 'Your usual'
                : '${Fmt.percent(quote.feeRatio, decimals: 1)} in fees',
            trailing: Text(total, style: context.text.titleLarge),
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: share.clamp(0.02, 1),
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(7),
                  color: tone,
                  backgroundColor: tone.withValues(alpha: 0.12),
                ),
              ),
              Text(
                '$fee fees',
                style: context.text.labelMedium?.copyWith(color: tone),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
