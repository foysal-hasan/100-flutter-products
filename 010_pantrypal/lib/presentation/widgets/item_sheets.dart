import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/pantry_event.dart';
import '../../domain/pantry_item.dart';
import '../../domain/storage_spot.dart';
import '../actions.dart';
import '../formatting.dart';
import 'shelf.dart';

class UseSheet extends StatefulWidget {
  const UseSheet({super.key, required this.item});

  final PantryItem item;

  @override
  State<UseSheet> createState() => _UseSheetState();
}

class _UseSheetState extends State<UseSheet> {
  int _amount = 1;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final left = item.quantity - _amount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('How much did you use?', style: context.text.headlineSmall),
        const SizedBox(height: Gap.lg),
        Row(
          children: [
            Expanded(
              child: Text(
                amountLabel(_amount, item.unit),
                style: context.text.titleLarge,
              ),
            ),
            QuantityStepper(
              value: _amount,
              max: item.quantity,
              onChanged: (v) => setState(() => _amount = v),
            ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        Text(
          left == 0
              ? 'That is all of it.'
              : '${amountLabel(left, item.unit)} left'
                    '${left <= item.minimum ? ', it goes on the shopping list' : ''}.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.xl),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              // The sheet's context is gone after the pop.
              final page = Navigator.of(context).context;
              context.pop<void>();
              page.useItem(item, _amount);
            },
            child: const Text('Oldest first, done'),
          ),
        ),
      ],
    );
  }
}

class WasteSheet extends StatefulWidget {
  const WasteSheet({super.key, required this.item, required this.batch});

  final PantryItem item;
  final Batch batch;

  @override
  State<WasteSheet> createState() => _WasteSheetState();
}

class _WasteSheetState extends State<WasteSheet> {
  late int _amount = widget.batch.quantity;
  late String _reason =
      daysUntil(widget.item.expiryOf(widget.batch), Clock.now()) < 0
      ? wasteReasons.first
      : wasteReasons[1];

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('What happened?', style: context.text.headlineSmall),
        const SizedBox(height: Gap.xs),
        Text(
          'Knowing why helps you buy the right amount next time.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final reason in wasteReasons)
              ChoiceChip(
                label: Text(
                  reason,
                  style: TextStyle(
                    color: reason == _reason
                        ? context.colors.onPrimary
                        : context.colors.onSurface,
                  ),
                ),
                selected: reason == _reason,
                onSelected: (_) => setState(() => _reason = reason),
              ),
          ],
        ),
        const SizedBox(height: Gap.lg),
        Row(
          children: [
            Expanded(
              child: Text(
                '${amountLabel(_amount, item.unit)}, '
                '${context.money(_amount * item.price)}',
                style: context.text.titleMedium,
              ),
            ),
            QuantityStepper(
              value: _amount,
              max: widget.batch.quantity,
              onChanged: (v) => setState(() => _amount = v),
            ),
          ],
        ),
        const SizedBox(height: Gap.xl),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.colors.error,
              foregroundColor: context.colors.onError,
            ),
            onPressed: () {
              final page = Navigator.of(context).context;
              context.pop<void>();
              page.wasteItem(item, widget.batch.id, _amount, _reason);
            },
            child: const Text('Throw away'),
          ),
        ),
      ],
    );
  }
}

class AddStockSheet extends StatefulWidget {
  const AddStockSheet({super.key, required this.item});

  final PantryItem item;

  @override
  State<AddStockSheet> createState() => _AddStockSheetState();
}

class _AddStockSheetState extends State<AddStockSheet> {
  late int _amount = widget.item.restockAmount;
  late DateTime _expiry = () {
    final now = Clock.now();
    return DateTime(now.year, now.month, now.day + widget.item.shelfDays);
  }();

  Future<void> _pickDate() async {
    final now = Clock.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry,
      firstDate: now.dateOnly,
      lastDate: DateTime(now.year + 12),
    );
    if (picked != null && mounted) setState(() => _expiry = picked);
  }

  Future<void> _save() async {
    final item = widget.item;
    final items = context.read<CollectionCubit<PantryItem>>();
    final events = context.read<CollectionCubit<PantryEvent>>();
    final event = context.eventFor(item, EventKind.bought, _amount);
    context.pop<void>();
    final saved = await items.update(
      item.add(
        Batch(
          id: newId(),
          quantity: _amount,
          expiresOn: _expiry,
          addedOn: Clock.now().dateOnly,
        ),
      ),
    );
    if (saved) await events.add(event);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Add ${widget.item.name}', style: context.text.headlineSmall),
      const SizedBox(height: Gap.lg),
      Row(
        children: [
          Expanded(
            child: Text(
              amountLabel(_amount, widget.item.unit),
              style: context.text.titleLarge,
            ),
          ),
          QuantityStepper(
            value: _amount,
            onChanged: (v) => setState(() => _amount = v),
          ),
        ],
      ),
      const SizedBox(height: Gap.md),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.event_rounded),
        title: Text('Good until ${Fmt.date(_expiry)}'),
        subtitle: const Text('Tap to match the package'),
        onTap: _pickDate,
      ),
      const SizedBox(height: Gap.lg),
      SizedBox(
        width: double.infinity,
        child: FilledButton(onPressed: _save, child: const Text('Add')),
      ),
    ],
  );
}

class MoveSheet extends StatelessWidget {
  const MoveSheet({super.key, required this.item});

  final PantryItem item;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Where is it now?', style: context.text.headlineSmall),
      const SizedBox(height: Gap.sm),
      for (final spot in context.watch<CollectionCubit<StorageSpot>>().items)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(spotIcon(spot.kind), color: context.colors.primary),
          title: Text(spot.name),
          trailing: spot.id == item.spotId
              ? Icon(Icons.check_rounded, color: context.colors.primary)
              : null,
          onTap: () {
            context.read<CollectionCubit<PantryItem>>().update(
              item.copyWith(spotId: spot.id),
            );
            context.pop<void>();
          },
        ),
    ],
  );
}
