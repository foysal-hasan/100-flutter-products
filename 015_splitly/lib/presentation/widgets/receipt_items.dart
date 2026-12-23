import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/money.dart';
import '../../domain/split.dart';
import '../../domain/tab_book.dart';
import '../book_context.dart';
import 'common.dart';

/// Editable receipt lines with the people who shared each of them.
class ReceiptItems extends StatelessWidget {
  const ReceiptItems({
    super.key,
    required this.items,
    required this.group,
    required this.total,
    required this.onChanged,
  });

  final List<ReceiptItem> items;
  final Group group;
  final int total;
  final ValueChanged<List<ReceiptItem>> onChanged;

  Future<void> _edit(BuildContext context, {int? index}) async {
    final item = await context.sheet<ReceiptItem>(
      (_) => _ItemSheet(
        group: group,
        initial: index == null ? null : items[index],
      ),
    );
    if (item == null) return;
    onChanged([
      for (final (i, old) in items.indexed) i == index ? item : old,
      if (index == null) item,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final format = group.currency.format;
    final extra = total - items.fold<int>(0, (s, i) => s + i.cents);
    return Column(
      children: [
        for (final (i, item) in items.indexed)
          _ItemRow(
            item,
            book: book,
            price: format(item.cents),
            onTap: () => _edit(context, index: i),
            onRemove: () => onChanged([...items]..removeAt(i)),
          ),
        const SizedBox(height: Gap.sm),
        OutlinedButton.icon(
          onPressed: () => _edit(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add item'),
        ),
        if (items.isNotEmpty && extra > 0)
          Padding(
            padding: const EdgeInsets.only(top: Gap.md),
            child: Muted(
              '${format(extra)} for tax, tip or service is shared in '
              'proportion to the items.',
              maxLines: 2,
              align: TextAlign.center,
            ),
          ),
      ],
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow(
    this.item, {
    required this.book,
    required this.price,
    required this.onTap,
    required this.onRemove,
  });

  final ReceiptItem item;
  final TabBook book;
  final String price;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.sm),
    child: AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Muted(price),
              ],
            ),
          ),
          AvatarStack(item.sharedBy, book: book, size: 28),
          IconButton(
            tooltip: 'Remove ${item.name}',
            onPressed: onRemove,
            icon: const Icon(Icons.close_rounded, size: 19),
          ),
        ],
      ),
    ),
  );
}

class _ItemSheet extends StatefulWidget {
  const _ItemSheet({required this.group, this.initial});

  final Group group;
  final ReceiptItem? initial;

  @override
  State<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<_ItemSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _price = TextEditingController(
    text: widget.initial == null ? '' : centsText(widget.initial!.cents),
  );
  late final Set<String> _people = {...widget.initial?.sharedBy ?? const []};

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate() || _people.isEmpty) return;
    context.pop(
      ReceiptItem(
        name: _name.text.trim(),
        cents: parseCents(_price.text)!,
        sharedBy: widget.group.members.where(_people.contains).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Receipt item', style: context.text.titleLarge),
          const SizedBox(height: Gap.lg),
          TextFormField(
            key: const ValueKey('item'),
            controller: _name,
            maxLength: 30,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Item'),
          ),
          TextFormField(
            key: const ValueKey('price'),
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) =>
                (parseCents(v ?? '') ?? 0) > 0 ? null : 'Enter the price',
            decoration: InputDecoration(
              labelText: 'Price',
              prefixText: '${widget.group.currency.symbol.trim()} ',
            ),
          ),
          const SectionHeader('Who had it?'),
          Wrap(
            spacing: Gap.sm,
            children: [
              for (final m in widget.group.members)
                FilterChip(
                  avatar: PersonAvatar(m, book: book, size: 24),
                  showCheckmark: false,
                  label: Text(
                    book.nameOf(m),
                    style: TextStyle(
                      color: _people.contains(m)
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: _people.contains(m),
                  onSelected: (on) =>
                      setState(() => on ? _people.add(m) : _people.remove(m)),
                ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          FilledButton(
            onPressed: _people.isEmpty ? null : _save,
            child: Text(_people.isEmpty ? 'Choose who had it' : 'Save item'),
          ),
        ],
      ),
    );
  }
}
