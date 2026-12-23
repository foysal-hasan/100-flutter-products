import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/pantry_item.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import 'item_sheets.dart';

/// Stock with one date: how long it keeps and what can be done with it.
class BatchCard extends StatelessWidget {
  const BatchCard({super.key, required this.item, required this.batch});

  final PantryItem item;
  final Batch batch;

  Future<void> _changeDate(BuildContext context) async {
    final now = Clock.now();
    final cubit = context.read<CollectionCubit<PantryItem>>();
    final picked = await showDatePicker(
      context: context,
      initialDate: batch.expiresOn,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 12),
    );
    if (picked != null) await cubit.update(item.setExpiry(batch.id, picked));
  }

  @override
  Widget build(BuildContext context) {
    final now = Clock.now();
    final soon = context.select((PreferencesCubit c) => c.state.soonDays);
    final expiry = item.expiryOf(batch);
    final tone = freshnessColor(freshnessOf(expiry, now, soon));
    final total = daysUntil(expiry, batch.addedOn).clamp(1, 5000);
    final left = daysUntil(expiry, now).clamp(0, total);
    final opened = batch.openedOn;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 6, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  amountLabel(batch.quantity, item.unit),
                  style: context.text.titleMedium,
                ),
              ),
              if (opened != null) const Pill('Open'),
              PopupMenuButton<VoidCallback>(
                tooltip: 'Options for this stock',
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: () => context.useItem(item, 1, batchId: batch.id),
                    child: const Text('Use one'),
                  ),
                  if (opened == null && item.openDays != null)
                    PopupMenuItem(
                      value: () => context.openBatch(item, batch.id),
                      child: const Text('I opened one'),
                    ),
                  PopupMenuItem(
                    value: () => _changeDate(context),
                    child: const Text('Change date'),
                  ),
                  PopupMenuItem(
                    value: () => context.sheet<void>(
                      (_) => WasteSheet(item: item, batch: batch),
                    ),
                    child: const Text('Throw away'),
                  ),
                ],
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: LinearProgressIndicator(
              minHeight: 7,
              borderRadius: BorderRadius.circular(7),
              color: tone,
              backgroundColor: tone.withValues(alpha: 0.18),
              value: left / total,
            ),
          ),
          const SizedBox(height: Gap.sm),
          Text(
            '${expiryLabel(expiry)}, ${Fmt.date(expiry)}',
            style: context.text.bodyMedium?.copyWith(
              color: tone,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (opened != null)
            Text(
              'Opened ${Fmt.dayMonth(opened)}, printed date '
              '${Fmt.dayMonth(batch.expiresOn)}',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
