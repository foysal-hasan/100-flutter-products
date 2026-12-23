import 'package:currencygo/core/core.dart';

import '../../domain/currency.dart';
import '../../domain/payment.dart';
import '../cubits/converter_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../travel_context.dart';
import '../widgets/bits.dart';
import '../widgets/currency_badge.dart';
import '../widgets/keypad.dart';
import '../widgets/save_conversion_sheet.dart';
import 'compare_page.dart';
import 'currency_picker_page.dart';
import 'history_page.dart';
import 'rate_detail_page.dart';
import 'travel_settings_page.dart';

class ConvertPage extends StatelessWidget {
  const ConvertPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('CurrencyGo'),
      actions: [
        IconButton(
          tooltip: 'Saved conversions',
          onPressed: () => context.push<void>(const HistoryPage()),
          icon: const Icon(Icons.bookmarks_outlined),
        ),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const TravelSettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
        const SizedBox(width: 4),
      ],
    ),
    body: CollectionView<Currency>(
      builder: (context, currencies) =>
          BlocBuilder<ConverterCubit, ConverterState>(
            builder: (context, state) {
              final settings = context.watch<SettingsCubit>().state;
              final option = context
                  .watch<CollectionCubit<PaymentOption>>()
                  .byId(settings.optionId);
              final base = currencies.firstWhere(
                (c) => c.id == state.base,
                orElse: () => currencies.first,
              );
              final targets = currencies
                  .where((c) => c.favourite && c.id != base.id)
                  .toList();
              final fees = settings.includeFees && option != null;
              final usd = base.rate == 0 ? 0.0 : state.amount / base.rate;
              final cost = fees ? option.costOf(usd) : usd;
              return Column(
                children: [
                  _AmountCard(state: state, base: base),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                    child: Row(
                      spacing: 8,
                      children: [
                        FilterChip(
                          label: Text(
                            option == null
                                ? 'Card fees'
                                : 'Fees: ${option.name}',
                            style: TextStyle(
                              color: fees
                                  ? context.colors.onPrimary
                                  : context.colors.onSurface,
                            ),
                          ),
                          selected: fees,
                          onSelected: option == null
                              ? null
                              : (v) => context.read<SettingsCubit>().change(
                                  settings.copyWith(includeFees: v),
                                ),
                        ),
                        ActionChip(
                          avatar: const Icon(Icons.balance_rounded, size: 18),
                          label: const Text('Best way to pay'),
                          onPressed: () => context.push<void>(
                            ComparePage(amount: state.amount, code: base.id),
                          ),
                        ),
                        ActionChip(
                          avatar: const Icon(
                            Icons.bookmark_add_outlined,
                            size: 18,
                          ),
                          label: const Text('Save'),
                          onPressed: state.amount == 0
                              ? null
                              : () => context.sheet<void>(
                                  (_) => SaveConversionSheet(
                                    from: base,
                                    amount: state.amount,
                                  ),
                                ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: targets.isEmpty
                        ? const EmptyState(
                            icon: Icons.star_outline_rounded,
                            title: 'No favourites yet',
                            message:
                                'Star currencies in Rates to see them here.',
                          )
                        : ListView(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            children: [
                              for (final target in targets)
                                _TargetRow(
                                  base: base,
                                  target: target,
                                  value: cost * target.rate,
                                ),
                            ],
                          ),
                  ),
                  const Keypad(),
                ],
              );
            },
          ),
    ),
  );
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({
    required this.base,
    required this.target,
    required this.value,
  });

  final Currency base;
  final Currency target;
  final double value;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onLongPress: () =>
        context.push<void>(RateDetailPage(from: base.id, to: target.id)),
    child: RowTile(
      padding: const EdgeInsets.symmetric(vertical: 7),
      leading: CurrencyBadge(target),
      title: target.id,
      subtitle: '1 ${base.id} = ${formatRate(base.convert(1, target))}',
      trailing: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 190),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            target.format(value),
            style: context.text.titleLarge?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
      onTap: () =>
          context.read<ConverterCubit>().show(target.round(value), target.id),
    ),
  );
}

class _AmountCard extends StatelessWidget {
  const _AmountCard({required this.state, required this.base});

  final ConverterState state;
  final Currency base;

  @override
  Widget build(BuildContext context) {
    final isHome = context.watchHome().id == base.id;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(8, 12, 20, 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF064E3B), Color(0xFF047857)],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => pickCurrency(
              context,
              title: 'Convert from',
              selected: base.id,
              onPicked: context.read<ConverterCubit>().selectBase,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        base.id,
                        style: context.text.headlineSmall?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const Icon(
                        Icons.expand_more_rounded,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  Text(
                    isHome ? 'Home currency' : base.region,
                    style: context.text.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${base.symbol}${state.input.replaceAll('-', '−')}',
                    style: context.text.displaySmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                if (state.isExpression)
                  Text(
                    '= ${base.format(state.amount)}',
                    style: context.text.titleSmall?.copyWith(
                      color: const Color(0xFFFCD34D),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
