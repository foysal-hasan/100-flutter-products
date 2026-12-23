import 'package:trailmark/core/core.dart';

import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/landscape.dart';
import '../widgets/trail_card.dart';

Future<void> _editName(BuildContext context, {TrailList? existing}) =>
    context.sheet<void>((_) => _ListForm(existing: existing));

class ListsPage extends StatelessWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your lists')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_list',
      backgroundColor: context.colors.primary,
      foregroundColor: context.colors.onPrimary,
      onPressed: () => _editName(context),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New list'),
    ),
    body: CollectionView<TrailList>(
      builder: (context, lists) {
        final trails = context.watch<CollectionCubit<Trail>>();
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
          itemCount: lists.length,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, i) {
            final list = lists[i];
            final inside = [for (final id in list.trailIds) ?trails.byId(id)];
            return AppCard(
              padding: EdgeInsets.zero,
              onTap: () => context.push<void>(ListPage(listId: list.id)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 104,
                    child: inside.isEmpty
                        ? ColoredBox(
                            color: context.colors.outlineVariant,
                            child: const Center(
                              child: Icon(Icons.terrain_rounded, size: 36),
                            ),
                          )
                        : Row(
                            spacing: 3,
                            children: [
                              for (final t in inside.take(3))
                                Expanded(child: Landscape(t)),
                            ],
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            list.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleLarge,
                          ),
                        ),
                        Text(
                          '${inside.length} trails',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    ),
  );
}

class ListPage extends StatelessWidget {
  const ListPage({super.key, required this.listId});

  final String listId;

  void _delete(BuildContext context, TrailList list) {
    final cubit = context.read<CollectionCubit<TrailList>>()..remove(list.id);
    showUndo(context, '${list.name} deleted', () => cubit.add(list));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final lists = context.watch<CollectionCubit<TrailList>>();
    final list = lists.byId(listId);
    if (list == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.bookmarks_outlined,
          title: 'This list was deleted',
        ),
      );
    }
    final all = context.watch<CollectionCubit<Trail>>();
    final settings = context.watch<SettingsCubit>().state;
    final trails = [for (final id in list.trailIds) ?all.byId(id)];
    return Scaffold(
      appBar: AppBar(
        title: Text(list.name),
        actions: [
          if (!list.isFavourites) ...[
            IconButton(
              tooltip: 'Rename list',
              onPressed: () => _editName(context, existing: list),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete list',
              onPressed: () => _delete(context, list),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      body: trails.isEmpty
          ? const EmptyState(
              icon: Icons.bookmark_border_rounded,
              title: 'No trails here yet',
              message: 'Use the bookmark on any trail to add it.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              children: [
                Text(
                  '${settings.distance(trails.fold(0, (s, t) => s + t.km))} '
                  'and ${settings.height(trails.fold(0, (s, t) => s + t.gain))} '
                  'of climbing in total',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.sm),
                for (final t in trails)
                  TrailRow(
                    t,
                    trailing: IconButton(
                      tooltip: 'Remove ${t.name}',
                      onPressed: () {
                        lists.update(list.toggle(t.id));
                        showUndo(
                          context,
                          '${t.name} removed',
                          () => lists.update(list),
                        );
                      },
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _ListForm extends StatefulWidget {
  const _ListForm({this.existing});

  final TrailList? existing;

  @override
  State<_ListForm> createState() => _ListFormState();
}

class _ListFormState extends State<_ListForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<TrailList>>();
    final name = _name.text.trim();
    final existing = widget.existing;
    existing == null
        ? cubit.add(TrailList(id: newId(), name: name))
        : cubit.update(existing.rename(name));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text(
          widget.existing == null ? 'New list' : 'Rename list',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 30,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save list')),
      ],
    ),
  );
}
