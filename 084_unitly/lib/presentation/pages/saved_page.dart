import 'package:unitly/core/core.dart';

import '../../domain/records.dart';
import '../../domain/units.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/category_style.dart';
import 'converter_page.dart';

/// Saved conversions and favourite pairs.
class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Saved'),
        bottom: const TabBar(
          tabs: [
            Tab(text: 'History'),
            Tab(text: 'Favourites'),
          ],
        ),
      ),
      body: const TabBarView(children: [_History(), _Favourites()]),
    ),
  );
}

class _History extends StatefulWidget {
  const _History();

  @override
  State<_History> createState() => _HistoryState();
}

class _HistoryState extends State<_History> {
  UnitCategory? _category;

  Future<void> _clear() async {
    final confirmed = await context.confirm(
      title: 'Clear history?',
      message: 'Conversions with a note stay.',
      action: 'Clear',
    );
    if (!confirmed || !mounted) return;
    final cubit = context.read<CollectionCubit<Conversion>>();
    final removed = cubit.items.where((c) => c.note.isEmpty).toList();
    for (final item in removed) {
      cubit.remove(item.id);
    }
    if (removed.isEmpty) return;
    context.showUndo('${removed.length} conversions cleared', () {
      for (final item in removed) {
        cubit.add(item);
      }
    });
  }

  @override
  Widget build(BuildContext context) => CollectionView<Conversion>(
    empty: EmptyState(
      icon: Icons.history_rounded,
      title: 'No saved conversions',
      message: 'Tap Save on a conversion to keep it here.',
      actionLabel: 'Convert something',
      onAction: () => AppShell.goTo(context, 0),
    ),
    builder: (context, all) {
      final used = {for (final c in all) c.category};
      // The last entry of the chosen category may have been deleted.
      final category = used.contains(_category) ? _category : null;
      final items =
          all.where((c) => category == null || c.category == category).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return ListView.builder(
        padding: const EdgeInsets.only(bottom: 32),
        itemCount: items.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) {
            return ChoiceChips<UnitCategory?>(
              values: [null, ...UnitCategory.values.where(used.contains)],
              selected: category,
              labelOf: (c) => c?.label ?? 'All',
              onSelected: (c) => setState(() => _category = c),
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            );
          }
          if (i == items.length + 1) {
            return Center(
              child: TextButton.icon(
                onPressed: _clear,
                icon: const Icon(Icons.delete_sweep_outlined),
                label: const Text('Clear history'),
              ),
            );
          }
          return _ConversionRow(items[i - 1]);
        },
      );
    },
  );
}

class _ConversionRow extends StatelessWidget {
  const _ConversionRow(this.item);

  final Conversion item;

  Future<void> _editNote(BuildContext context) async {
    final cubit = context.read<CollectionCubit<Conversion>>();
    final note = await context.sheet<String>((_) => _NoteForm(note: item.note));
    if (note == null) return;
    cubit.update(
      Conversion(
        id: item.id,
        category: item.category,
        from: item.from,
        to: item.to,
        value: item.value,
        createdAt: item.createdAt,
        note: note,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watchCatalog();
    final settings = context.watch<SettingsCubit>().state;
    final from = catalog.find(item.category, item.from);
    final to = catalog.find(item.category, item.to);
    return Dismissible(
      key: ValueKey(item.id),
      background: ColoredBox(color: context.colors.errorContainer),
      onDismissed: (_) {
        final cubit = context.read<CollectionCubit<Conversion>>()
          ..remove(item.id);
        context.showUndo('Conversion deleted', () => cubit.add(item));
      },
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        leading: CategoryBadge(item.category),
        title: Text(
          from == null || to == null
              ? '${settings.format(item.value)} ${item.from}'
              : '${settings.format(item.value)} ${item.from} = '
                    '${settings.format(convert(item.value, from, to))} ${item.to}',
          style: context.text.titleMedium,
        ),
        subtitle: Text(
          [
            if (item.note.isNotEmpty) item.note,
            Fmt.ago(item.createdAt),
          ].join(', '),
        ),
        trailing: IconButton(
          tooltip: item.note.isEmpty ? 'Add note' : 'Edit note',
          onPressed: () => _editNote(context),
          icon: Icon(
            item.note.isEmpty
                ? Icons.note_add_outlined
                : Icons.sticky_note_2_outlined,
            size: 20,
          ),
        ),
        onTap: from == null || to == null
            ? null
            : () => context.push<void>(
                ConverterPage(
                  category: item.category,
                  from: item.from,
                  to: item.to,
                  value: item.value,
                ),
              ),
      ),
    );
  }
}

class _NoteForm extends StatefulWidget {
  const _NoteForm({required this.note});

  final String note;

  @override
  State<_NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<_NoteForm> {
  late final _note = TextEditingController(text: widget.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      Text('Note', style: context.text.titleLarge),
      TextField(
        controller: _note,
        autofocus: true,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'What was it for?'),
      ),
      FilledButton(
        onPressed: () => context.pop(_note.text.trim()),
        child: const Text('Save note'),
      ),
    ],
  );
}

class _Favourites extends StatelessWidget {
  const _Favourites();

  @override
  Widget build(BuildContext context) => CollectionView<Favourite>(
    empty: EmptyState(
      icon: Icons.star_outline_rounded,
      title: 'No favourites',
      message: 'Tap the star on any conversion to keep it here.',
      actionLabel: 'Browse units',
      onAction: () => AppShell.goTo(context, 0),
    ),
    builder: (context, items) => ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _FavouriteCard(items[i]),
    ),
  );
}

class _FavouriteCard extends StatelessWidget {
  const _FavouriteCard(this.item);

  final Favourite item;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watchCatalog();
    final settings = context.watch<SettingsCubit>().state;
    final from = catalog.find(item.category, item.from);
    final to = catalog.find(item.category, item.to);
    if (from == null || to == null) return const SizedBox.shrink();
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      onTap: () => context.push<void>(
        ConverterPage(category: item.category, from: item.from, to: item.to),
      ),
      child: Row(
        children: [
          CategoryBadge(item.category),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${from.name} to ${to.name}',
                  style: context.text.titleSmall,
                ),
                Text(
                  '1 ${from.symbol} = ${settings.format(convert(1, from, to))} ${to.symbol}',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Remove favourite',
            onPressed: () {
              final cubit = context.read<CollectionCubit<Favourite>>()
                ..remove(item.id);
              context.showUndo('Favourite removed', () => cubit.add(item));
            },
            icon: const Icon(Icons.star_rounded, color: Color(0xFFF5A524)),
          ),
        ],
      ),
    );
  }
}
