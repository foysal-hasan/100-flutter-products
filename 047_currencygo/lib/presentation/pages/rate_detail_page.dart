import 'package:currencygo/core/core.dart';

import '../../domain/currency.dart';
import '../cubits/converter_cubit.dart';
import '../travel_context.dart';
import '../widgets/bits.dart';
import 'alert_form_page.dart';
import 'cheat_sheet_page.dart';

class RateDetailPage extends StatefulWidget {
  const RateDetailPage({super.key, required this.from, required this.to});

  final String from;
  final String to;

  @override
  State<RateDetailPage> createState() => _RateDetailPageState();
}

class _RateDetailPageState extends State<RateDetailPage> {
  late String _from = widget.from;
  late String _to = widget.to;
  int _days = 30;

  void _swap() => setState(() {
    final previous = _from;
    _from = _to;
    _to = previous;
  });

  @override
  Widget build(BuildContext context) {
    context.watchCurrencies();
    final from = context.currency(_from);
    final to = context.currency(_to);
    if (from == null || to == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final all = from.historyAgainst(to);
    final stats = RateStats(
      all.sublist((all.length - _days).clamp(0, all.length)),
    );
    final tone = stats.change < 0
        ? context.colors.error
        : context.colors.primary;
    return Scaffold(
      appBar: AppBar(
        title: Text('$_from to $_to'),
        actions: [
          IconButton(
            tooltip: 'Swap currencies',
            onPressed: _swap,
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
          IconButton(
            tooltip: to.favourite ? 'Remove favourite' : 'Add favourite',
            onPressed: () => context.read<CollectionCubit<Currency>>().update(
              to.copyWith(favourite: !to.favourite),
            ),
            icon: Icon(
              to.favourite ? Icons.star_rounded : Icons.star_outline_rounded,
              color: context.colors.tertiary,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            '1 ${from.name} equals',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              '${formatRate(from.convert(1, to))} $_to',
              style: context.text.displaySmall,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${stats.change >= 0 ? '+' : ''}'
            '${Fmt.percent(stats.change, decimals: 2)} in $_days days',
            style: context.text.titleMedium?.copyWith(color: tone),
          ),
          const SizedBox(height: Gap.xl),
          LineChart(
            values: stats.values,
            height: 200,
            color: tone,
            labels: [
              Fmt.dayMonth(DateTime.now().subtract(Duration(days: _days - 1))),
              'Today',
            ],
          ),
          const SizedBox(height: Gap.lg),
          ChoiceChips<int>(
            values: const [7, 30, 60, 90],
            selected: _days,
            labelOf: (d) => '$d days',
            onSelected: (d) => setState(() => _days = d),
          ),
          const SizedBox(height: Gap.lg),
          _RangeCard(stats: stats),
          const SizedBox(height: Gap.lg),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () =>
                      context.push<void>(AlertFormPage(from: _from, to: _to)),
                  icon: const Icon(Icons.notification_add_outlined, size: 20),
                  label: const Text('Set alert'),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push<void>(
                    CheatSheetPage(local: _to, home: _from),
                  ),
                  icon: const Icon(Icons.style_outlined, size: 20),
                  label: const Text('Cheat sheet'),
                ),
              ),
            ],
          ),
          const SectionHeader('Common amounts'),
          for (final amount in [10.0, 50.0, 100.0, 500.0])
            InkWell(
              onTap: () {
                context.read<ConverterCubit>().show(amount, _from);
                Navigator.of(context).popUntil((route) => route.isFirst);
                context.toast('$_from ${Fmt.number(amount)} is on the keypad');
              },
              child: InfoRow(
                from.format(amount),
                to.format(from.convert(amount, to)),
                strong: true,
              ),
            ),
        ],
      ),
    );
  }
}

class _RangeCard extends StatelessWidget {
  const _RangeCard({required this.stats});

  final RateStats stats;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(stats.verdict, style: context.text.titleSmall),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, box) => SizedBox(
            height: 16,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: LinearGradient(
                      colors: [
                        context.colors.outlineVariant,
                        context.colors.primary,
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: (box.maxWidth - 16) * stats.position,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.colors.tertiary,
                      border: Border.all(
                        color: context.colors.surfaceContainerLowest,
                        width: 3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        InfoRow('Low', formatRate(stats.low)),
        InfoRow('Average', formatRate(stats.average)),
        InfoRow('High', formatRate(stats.high)),
      ],
    ),
  );
}
