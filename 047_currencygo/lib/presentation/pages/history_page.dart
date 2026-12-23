import 'package:currencygo/core/core.dart';

import '../../domain/payment.dart';
import '../cubits/converter_cubit.dart';
import '../travel_context.dart';
import '../widgets/bits.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _query = '';

  void _remove(SavedConversion item) {
    final cubit = context.read<CollectionCubit<SavedConversion>>()
      ..remove(item.id);
    showUndo(context, 'Conversion removed', () => cubit.add(item));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saved conversions')),
    body: CollectionView<SavedConversion>(
      empty: const EmptyState(
        icon: Icons.bookmarks_outlined,
        title: 'Nothing saved',
        message: 'Save a quote to see how it changes with the rate.',
      ),
      builder: (context, items) {
        context.watchCurrencies();
        final shown =
            items
                .where(
                  (c) => '${c.note} ${c.from} ${c.to}'.toLowerCase().contains(
                    _query.trim().toLowerCase(),
                  ),
                )
                .toList()
              ..sort((a, b) => b.date.compareTo(a.date));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            SearchField(
              hint: 'Search notes and codes',
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: Gap.lg),
            if (shown.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matches',
                ),
              ),
            for (final item in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ConversionCard(
                  item: item,
                  onRemove: () => _remove(item),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _ConversionCard extends StatelessWidget {
  const _ConversionCard({required this.item, required this.onRemove});

  final SavedConversion item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final from = context.currency(item.from);
    final to = context.currency(item.to);
    if (from == null || to == null) return const SizedBox.shrink();
    final now = item.amount * from.convert(1, to);
    final drift = item.drift(from.convert(1, to));
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      onTap: () {
        context.read<ConverterCubit>().show(item.amount, item.from);
        context.pop<void>();
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.note.isEmpty ? '${item.from} to ${item.to}' : item.note,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '${from.format(item.amount)} on ${Fmt.date(item.date)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 24,
                  children: [
                    for (final (label, value) in [
                      ('Then', to.format(item.result)),
                      ('Now', to.format(now)),
                    ])
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: context.text.labelSmall),
                          Text(value, style: context.text.titleMedium),
                        ],
                      ),
                    Pill(
                      '${drift >= 0 ? '+' : ''}'
                      '${Fmt.percent(drift, decimals: 1)}',
                      color: drift.abs() < 0.0005
                          ? context.colors.onSurfaceVariant
                          : drift > 0
                          ? context.colors.primary
                          : context.colors.error,
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove conversion',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
