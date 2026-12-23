import 'package:flutter/services.dart';
import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../../domain/recipe.dart';
import '../../domain/shopping.dart';
import '../cubits/prefs_cubit.dart';

/// Shopping list for the next seven days, kept in sync with the plan.
List<ShoppingItem> watchShoppingList(BuildContext context) => shoppingList(
  entries: context.watch<CollectionCubit<FoodEntry>>().items,
  recipes: context.watch<CollectionCubit<Recipe>>().items,
  foods: context.watch<CollectionCubit<Food>>().items,
  marks: context.watch<CollectionCubit<ShoppingMark>>().items,
  today: DateTime.now().dateOnly,
);

class ShoppingPage extends StatefulWidget {
  const ShoppingPage({super.key});

  @override
  State<ShoppingPage> createState() => _ShoppingPageState();
}

class _ShoppingPageState extends State<ShoppingPage> {
  final _new = TextEditingController();

  @override
  void dispose() {
    _new.dispose();
    super.dispose();
  }

  void _add() {
    final name = _new.text.trim();
    if (name.isEmpty) return;
    context.read<CollectionCubit<ShoppingMark>>().add(
      ShoppingMark(id: newId(), name: name, manual: true),
    );
    _new.clear();
  }

  void _toggle(ShoppingItem item) {
    final marks = context.read<CollectionCubit<ShoppingMark>>();
    final existing = marks.byId(item.id);
    final mark = ShoppingMark(
      id: item.id,
      name: item.name,
      // Ticking adds what is still open to what was bought before.
      grams: item.done ? 0 : item.grams + (existing?.grams ?? 0),
      done: !item.done,
      manual: item.manual,
    );
    existing == null ? marks.add(mark) : marks.update(mark);
  }

  void _remove(ShoppingItem item) {
    final marks = context.read<CollectionCubit<ShoppingMark>>();
    final mark = marks.byId(item.id);
    if (mark == null) return;
    marks.remove(item.id);
    context.undoToast('${item.name} removed', () => marks.add(mark));
  }

  Future<void> _copy(List<ShoppingItem> items) async {
    final text = [
      for (final i in items)
        if (!i.done) '${i.name}${i.grams > 0 ? ', ${i.grams} g' : ''}',
    ].join('\n');
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) context.toast('List copied');
  }

  @override
  Widget build(BuildContext context) {
    final items = watchShoppingList(context);
    final open = items.where((i) => !i.done).toList();
    final done = items.where((i) => i.done).toList();
    final categories = {for (final i in open) i.category};
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: 'Copy list',
            onPressed: open.isEmpty ? null : () => _copy(items),
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          TextField(
            controller: _new,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(
              hintText: 'Add something else',
              suffixIcon: IconButton(
                tooltip: 'Add item',
                onPressed: _add,
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ),
          if (items.isEmpty)
            const EmptyState(
              icon: Icons.shopping_basket_outlined,
              title: 'Nothing to buy',
              message:
                  'Plan meals for the coming days and their '
                  'ingredients appear here.',
            ),
          for (final category in categories) ...[
            SectionHeader(
              category,
              padding: const EdgeInsets.only(top: Gap.lg, bottom: Gap.xs),
            ),
            for (final i in open)
              if (i.category == category) _row(i),
          ],
          if (done.isNotEmpty) ...[
            const SectionHeader(
              'In the bag',
              padding: EdgeInsets.only(top: Gap.lg, bottom: Gap.xs),
            ),
            for (final i in done) _row(i),
          ],
        ],
      ),
    );
  }

  Widget _row(ShoppingItem item) => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.leading,
    dense: true,
    value: item.done,
    onChanged: (_) => _toggle(item),
    title: Text(
      item.name,
      style: context.text.bodyLarge?.copyWith(
        decoration: item.done ? TextDecoration.lineThrough : null,
        color: item.done ? context.colors.onSurfaceVariant : null,
      ),
    ),
    secondary: item.manual
        ? IconButton(
            tooltip: 'Remove ${item.name}',
            onPressed: () => _remove(item),
            icon: const Icon(Icons.close_rounded, size: 18),
          )
        : Text('${item.grams} g', style: context.text.titleSmall),
  );
}
