import 'package:stockroom/core/core.dart';

import '../../domain/product.dart';
import '../../domain/stock_count.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/stock_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/category_style.dart';
import '../widgets/count_sheet.dart';
import '../widgets/form_fields.dart';
import '../widgets/movement_tile.dart';
import '../widgets/tone_pill.dart';

class CountPage extends StatelessWidget {
  const CountPage({super.key, required this.countId});

  final String countId;

  @override
  Widget build(BuildContext context) {
    final counts = context.watch<CollectionCubit<StockCount>>();
    final count = counts.byId(countId);
    if (count == null) return Scaffold(appBar: AppBar());
    final isCounting = count.status == CountStatus.counting;
    final canCount = isCounting && context.role.canOperate;
    final hideExpected =
        isCounting && context.watch<PreferencesCubit>().state.blindCounts;
    final value = varianceValue(
      count,
      context.watch<CollectionCubit<Product>>().items,
    );
    return Scaffold(
      appBar: AppBar(title: Text(count.number)),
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
                        context.locationName(count.locationId),
                        style: context.text.titleLarge,
                      ),
                    ),
                    TonePill(count.status.label, color: count.status.color),
                  ],
                ),
                Muted('${count.countedBy}, ${Fmt.date(count.startedAt)}'),
                const SizedBox(height: 14),
                LinearProgressIndicator(
                  value: count.countedLines / count.lines.length,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: context.colors.outlineVariant,
                ),
                const SizedBox(height: 8),
                Muted(
                  '${count.countedLines} of ${count.lines.length} shelves counted',
                ),
              ],
            ),
          ),
          if (!hideExpected && count.countedLines > 0) ...[
            const SizedBox(height: 12),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'Differences',
                    value: '${count.differences.length}',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Accuracy',
                    value: Fmt.percent(count.accuracy),
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'Value',
                    value:
                        '${value < 0 ? '−' : ''}${context.money(value.abs())}',
                  ),
                ),
              ],
            ),
          ],
          const SectionHeader('Shelves'),
          RowGroup(
            children: [
              for (final line in count.lines)
                _CountRow(
                  line,
                  hideExpected: hideExpected,
                  onTap: canCount
                      ? () => context.sheet<void>(
                          (_) => CountSheet(
                            line,
                            hideExpected: hideExpected,
                            onSave: (units) => counts.update(
                              counts
                                  .byId(countId)!
                                  .setCount(line.productId, units),
                            ),
                          ),
                        )
                      : null,
                ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: _CountActions(count),
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow(this.line, {required this.hideExpected, this.onTap});

  final CountLine line;
  final bool hideExpected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final counted = line.counted;
    final variance = line.variance;
    final color = counted == null
        ? context.colors.onSurfaceVariant
        : variance == 0 || hideExpected
        ? context.colors.primary
        : context.colors.tertiary;
    return InfoTile(
      onTap: onTap,
      leading: SizedBox(
        width: 44,
        child: Text(line.bin, style: context.text.titleSmall),
      ),
      title: line.name,
      subtitle: hideExpected
          ? counted == null
                ? 'Not counted'
                : 'Counted'
          : 'Books say ${line.expected}',
      trailing: counted == null
          ? Text(
              onTap == null ? 'Skipped' : 'Count',
              style: context.text.labelLarge?.copyWith(
                color: onTap == null ? color : context.colors.primary,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$counted', style: context.text.titleMedium),
                if (!hideExpected)
                  Text(
                    variance == 0
                        ? 'matches'
                        : '${variance > 0 ? '+' : '−'}${variance.abs()}',
                    style: context.text.labelMedium?.copyWith(color: color),
                  ),
              ],
            ),
    );
  }
}

class _CountActions extends StatelessWidget {
  const _CountActions(this.count);

  final StockCount count;

  Future<void> _post(BuildContext context) async {
    final desk = StockDesk.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await context.confirm(
      title: 'Post ${count.number}?',
      message: count.differences.isEmpty
          ? 'Every shelf matches. The count is closed.'
          : '${plural(count.differences.length, 'correction')} will change the stock.',
      action: 'Post',
    );
    if (!confirmed) return;
    final skipped = await desk.postCount(count);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          skipped.isEmpty
              ? 'Stock updated'
              : 'Not corrected, recount needed: ${skipped.join(', ')}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final role = context.role;
    switch (count.status) {
      case CountStatus.counting when role.canOperate:
        return BottomBar(
          child: FilledButton(
            onPressed: count.isComplete
                ? () => StockDesk.of(context).submitCount(count)
                : null,
            child: Text(
              count.isComplete
                  ? 'Submit for review'
                  : '${plural(count.lines.length - count.countedLines, 'shelf', 'shelves')} left',
            ),
          ),
        );
      case CountStatus.review when role.canManage:
        return BottomBar(
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => StockDesk.of(context).reopenCount(count),
                  child: const Text('Recount'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => _post(context),
                  child: const Text('Post corrections'),
                ),
              ),
            ],
          ),
        );
      case CountStatus.review:
        return const BottomBar(
          child: Muted('Waiting for a stock manager.', center: true),
        );
      case _:
        return const SizedBox.shrink();
    }
  }
}
