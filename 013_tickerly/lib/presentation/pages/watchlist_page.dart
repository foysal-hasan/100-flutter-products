import 'package:tickerly/core/core.dart';

import '../../domain/watchlist.dart';
import '../market_context.dart';
import '../widgets/change_text.dart';

/// Creates a watchlist and pops its id, or edits name, order and content of
/// the one with [listId].
class WatchlistPage extends StatefulWidget {
  const WatchlistPage({super.key, this.listId});

  final String? listId;

  @override
  State<WatchlistPage> createState() => _WatchlistPageState();
}

class _WatchlistPageState extends State<WatchlistPage> {
  final _form = GlobalKey<FormState>();
  late Watchlist _list =
      context.read<CollectionCubit<Watchlist>>().byId(widget.listId ?? '') ??
      Watchlist(id: newId(), name: '');
  late final _name = TextEditingController(text: _list.name);

  bool get _isNew => widget.listId == null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final error = Validators.required(value);
    if (error != null) return error;
    final taken = context.read<CollectionCubit<Watchlist>>().items.any(
      (l) =>
          l.id != _list.id &&
          l.name.toLowerCase() == value!.trim().toLowerCase(),
    );
    return taken ? 'You already have a list with this name' : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Watchlist>>();
    final list = _list.renamed(_name.text.trim());
    final saved = await (_isNew ? cubit.add(list) : cubit.update(list));
    if (saved && mounted) context.pop(list.id);
  }

  Future<void> _delete() async {
    final cubit = context.read<CollectionCubit<Watchlist>>();
    final original = cubit.byId(_list.id)!;
    if (!await cubit.remove(original.id) || !mounted) return;
    context
      ..undoable('${original.name} deleted', () => cubit.add(original))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final market = context.watchMarket();
    final others = market.values.where((s) => !_list.contains(s.id)).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'New watchlist' : 'Edit watchlist'),
        actions: [
          if (!_isNew)
            IconButton(
              tooltip: 'Delete watchlist',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: _save,
            child: const Text('Save watchlist'),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              key: const ValueKey('name'),
              controller: _name,
              maxLength: 20,
              textCapitalization: TextCapitalization.sentences,
              validator: _validate,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            if (_list.symbols.isNotEmpty) ...[
              const SectionHeader('In this list'),
              ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                onReorderItem: (from, to) =>
                    setState(() => _list = _list.moved(from, to)),
                children: [
                  for (final symbol in _list.symbols)
                    ListTile(
                      key: ValueKey(symbol),
                      contentPadding: const EdgeInsets.only(right: 32),
                      leading: IconButton(
                        tooltip: 'Remove $symbol',
                        onPressed: () =>
                            setState(() => _list = _list.toggled(symbol)),
                        icon: Icon(
                          Icons.remove_circle_outline_rounded,
                          color: changeColor(context, -1),
                        ),
                      ),
                      title: Text(symbol),
                      subtitle: Text(market[symbol]?.name ?? ''),
                    ),
                ],
              ),
            ],
            if (others.isNotEmpty) ...[
              const SectionHeader('Add stocks'),
              for (final s in others)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: TickerBadge(s.id),
                  title: Text(s.id),
                  subtitle: Text(s.name),
                  trailing: Icon(
                    Icons.add_circle_outline_rounded,
                    color: context.colors.primary,
                  ),
                  onTap: () => setState(() => _list = _list.toggled(s.id)),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
