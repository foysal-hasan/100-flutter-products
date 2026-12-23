import 'dart:math';

import 'package:solemate/core/core.dart';

import '../../domain/cart_line.dart';
import '../../domain/drop.dart';
import '../../domain/fit_profile.dart';
import '../../domain/order.dart';
import '../../domain/sneaker.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/cart_page.dart';
import 'size_grid.dart';

/// Bottom bar of a drop: enter, change or leave a draw, or buy a pair.
class DropActions extends StatelessWidget {
  const DropActions({
    super.key,
    required this.drop,
    required this.shoe,
    required this.entry,
  });

  final Drop drop;
  final Sneaker shoe;
  final DropEntry? entry;

  Future<int?> _pickSize(
    BuildContext context, {
    required String title,
    required String action,
    int? initial,
  }) => context.sheet<int>(
    (_) =>
        _SizeSheet(shoe: shoe, title: title, action: action, initial: initial),
  );

  Future<void> _enter(BuildContext context) async {
    final entries = context.read<CollectionCubit<DropEntry>>();
    final size = await _pickSize(
      context,
      title: 'Enter the draw',
      action: 'Enter for free',
    );
    if (size == null) return;
    final isEntered = await entries.add(
      DropEntry(
        id: drop.id,
        size: size,
        enteredAt: DateTime.now(),
        ticket: Random().nextInt(100),
      ),
    );
    if (isEntered && context.mounted) context.toast('You are in the draw');
  }

  Future<void> _changeSize(BuildContext context) async {
    final entries = context.read<CollectionCubit<DropEntry>>();
    final size = await _pickSize(
      context,
      title: 'Change your size',
      action: 'Save size',
      initial: entry!.size,
    );
    if (size == null) return;
    final isSaved = await entries.update(entry!.copyWith(size: size));
    if (isSaved && context.mounted) context.toast('Size changed');
  }

  Future<void> _leave(BuildContext context) async {
    final entries = context.read<CollectionCubit<DropEntry>>();
    final isSure = await context.confirm(
      title: 'Leave this draw?',
      message: 'You can enter again until it closes.',
      action: 'Leave',
    );
    if (isSure) await entries.remove(drop.id);
  }

  Future<void> _buy(
    BuildContext context,
    int size, {
    DateTime? reservedUntil,
  }) async {
    final cart = context.read<CartCubit>();
    final id = 'drop-${drop.id}';
    if (cart.byId(id) == null) {
      final isAdded = await cart.addLine(
        CartLine(
          id: id,
          productId: shoe.id,
          name: shoe.name,
          size: size,
          unitPrice: shoe.price,
          dropId: drop.id,
          reservedUntil: reservedUntil ?? drop.closesAt,
        ),
        limit: 1,
      );
      if (!isAdded) return;
    }
    if (context.mounted) await context.push<void>(const CartPage());
  }

  Future<void> _buyRelease(BuildContext context) async {
    final isInCart = context.read<CartCubit>().byId('drop-${drop.id}') != null;
    final size = isInCart
        ? 0
        : await _pickSize(context, title: 'Choose a size', action: 'Buy');
    if (size != null && context.mounted) await _buy(context, size);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final phase = drop.phaseAt(now);
    final alreadyBought = context.watch<CollectionCubit<Order>>().items.any(
      (order) =>
          order.cancelledAt == null &&
          order.lines.any((line) => line.dropId == drop.id),
    );
    final isSoldOut = shoe.sizesAt(now).isEmpty;
    final status = entry?.statusAt(drop, now);
    final Widget content;
    if (alreadyBought) {
      content = const _Note('You already bought your pair from this drop.');
    } else if (status == EntryStatus.won) {
      content = FilledButton(
        onPressed: () =>
            _buy(context, entry!.size, reservedUntil: entry!.buyBefore(drop)),
        child: Text('Buy your ${context.sizes.format(entry!.size)} pair'),
      );
    } else if (entry != null && entry!.canEdit(drop, now)) {
      content = Row(
        spacing: Gap.md,
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _leave(context),
              child: const Text('Leave draw'),
            ),
          ),
          Expanded(
            child: FilledButton(
              onPressed: () => _changeSize(context),
              child: const Text('Change size'),
            ),
          ),
        ],
      );
    } else if (phase == DropPhase.open) {
      content = FilledButton(
        onPressed: isSoldOut
            ? null
            : drop.kind == DropKind.draw
            ? () => _enter(context)
            : () => _buyRelease(context),
        child: Text(
          isSoldOut
              ? 'Sold out'
              : drop.kind == DropKind.draw
              ? 'Enter the draw'
              : 'Buy a pair',
        ),
      );
    } else {
      content = _Note(
        phase == DropPhase.upcoming
            ? '${drop.kind.explanation} Tap the bell for a reminder.'
            : status == EntryStatus.pending
            ? 'The draw is closed. Results arrive in your inbox.'
            : 'This drop is over.',
      );
    }
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: content,
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}

class _SizeSheet extends StatefulWidget {
  const _SizeSheet({
    required this.shoe,
    required this.title,
    required this.action,
    this.initial,
  });

  final Sneaker shoe;
  final String title;
  final String action;
  final int? initial;

  @override
  State<_SizeSheet> createState() => _SizeSheetState();
}

class _SizeSheetState extends State<_SizeSheet> {
  late int? _size = widget.initial;

  @override
  Widget build(BuildContext context) {
    final profile = context
        .watch<CollectionCubit<FitProfile>>()
        .items
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.title, style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          profile == null
              ? widget.shoe.fit.label
              : '${widget.shoe.fit.label}. We suggest '
                    '${context.sizes.format(profile.sizeFor(widget.shoe.fit))} '
                    'for you.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
        SizeGrid(
          available: widget.shoe.sizesAt(DateTime.now()),
          selected: _size,
          recommended: profile?.sizeFor(widget.shoe.fit),
          onSelected: (size) => setState(() => _size = size),
        ),
        const SizedBox(height: Gap.xl),
        FilledButton(
          onPressed: _size == null ? null : () => context.pop(_size),
          child: Text(widget.action),
        ),
      ],
    );
  }
}
