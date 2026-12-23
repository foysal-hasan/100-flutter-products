import 'package:currencygo/core/core.dart';

import '../../domain/currency.dart';
import '../cubits/converter_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/currency_badge.dart';
import 'currency_picker_page.dart';
import 'rate_detail_page.dart';

enum _Sort { favourites, name, movers }

class RatesPage extends StatefulWidget {
  const RatesPage({super.key});

  @override
  State<RatesPage> createState() => _RatesPageState();
}

class _RatesPageState extends State<RatesPage> {
  final _search = TextEditingController();
  _Sort _sort = _Sort.favourites;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  double _change(Currency from, Currency to) {
    final history = from.historyAgainst(to);
    return relativeChange(
      history.sublist((history.length - 7).clamp(0, history.length)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Rates')),
    body: CollectionView<Currency>(
      builder: (context, all) {
        final base = context.watch<ConverterCubit>().state.base;
        final from = all.firstWhere(
          (c) => c.id == base,
          orElse: () => all.first,
        );
        final shown =
            all
                .where((c) => c.id != from.id && c.matches(_search.text))
                .toList()
              ..sort(
                (a, b) => switch (_sort) {
                  _Sort.name => a.name.compareTo(b.name),
                  _Sort.movers => _change(
                    from,
                    b,
                  ).abs().compareTo(_change(from, a).abs()),
                  _Sort.favourites when a.favourite != b.favourite =>
                    a.favourite ? -1 : 1,
                  _Sort.favourites => a.name.compareTo(b.name),
                },
              );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            SearchField(
              controller: _search,
              hint: 'Code, currency or country',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Gap.md),
            Row(
              children: [
                Expanded(
                  child: ChoiceChips<_Sort>(
                    values: _Sort.values,
                    selected: _sort,
                    labelOf: (s) => switch (s) {
                      _Sort.favourites => 'Starred',
                      _Sort.name => 'A to Z',
                      _Sort.movers => 'Movers',
                    },
                    onSelected: (s) => setState(() => _sort = s),
                  ),
                ),
                TextButton.icon(
                  iconAlignment: IconAlignment.end,
                  onPressed: () => pickCurrency(
                    context,
                    title: 'Base currency',
                    selected: from.id,
                    onPicked: context.read<ConverterCubit>().selectBase,
                  ),
                  icon: const Icon(Icons.expand_more_rounded),
                  label: Text('1 ${from.id}'),
                ),
              ],
            ),
            const SizedBox(height: Gap.sm),
            if (shown.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 48),
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matching currency',
                  actionLabel: 'Clear search',
                  onAction: () => setState(_search.clear),
                ),
              ),
            for (final c in shown)
              _RateRow(from: from, to: c, change: _change(from, c)),
          ],
        );
      },
    ),
  );
}

class _RateRow extends StatelessWidget {
  const _RateRow({required this.from, required this.to, required this.change});

  final Currency from;
  final Currency to;
  final double change;

  @override
  Widget build(BuildContext context) {
    final tone = change < 0 ? context.colors.error : context.colors.primary;
    final history = from.historyAgainst(to);
    return RowTile(
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          CurrencyBadge(to),
          if (to.favourite)
            Positioned(
              right: -4,
              top: -4,
              child: Icon(
                Icons.star_rounded,
                size: 17,
                color: context.colors.tertiary,
              ),
            ),
        ],
      ),
      title: to.id,
      subtitle: to.name,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 56,
            child: LineChart(
              values: history.sublist((history.length - 30).clamp(0, 999)),
              height: 28,
              fill: false,
              strokeWidth: 1.8,
              color: tone,
            ),
          ),
          SizedBox(
            width: 92,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatRate(from.convert(1, to)),
                  style: context.text.titleMedium,
                ),
                Text(
                  '${change >= 0 ? '+' : ''}'
                  '${Fmt.percent(change, decimals: 2)}',
                  style: context.text.bodySmall?.copyWith(color: tone),
                ),
              ],
            ),
          ),
        ],
      ),
      onTap: () => context.push<void>(RateDetailPage(from: from.id, to: to.id)),
    );
  }
}
