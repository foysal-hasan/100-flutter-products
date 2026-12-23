import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../widgets/comic_cover.dart';
import '../widgets/ink.dart';
import '../widgets/library_view.dart';
import 'list_page.dart';

class ListsPage extends StatelessWidget {
  const ListsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Reading lists'),
      actions: [
        IconButton(
          tooltip: 'New list',
          onPressed: () => context.sheet<void>((_) => const ListFormSheet()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: LibraryView(
      builder: (context, library) => library.lists.isEmpty
          ? EmptyState(
              icon: Icons.format_list_numbered_rounded,
              title: 'Put a story in order',
              message: 'Lists follow crossovers across different series.',
              actionLabel: 'New list',
              onAction: () => context.sheet<void>((_) => const ListFormSheet()),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 12, 28),
              itemCount: library.lists.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (_, i) =>
                  _ListCard(library: library, list: library.lists[i]),
            ),
    ),
  );
}

class _ListCard extends StatelessWidget {
  const _ListCard({required this.library, required this.list});

  final Library library;
  final ReadingList list;

  @override
  Widget build(BuildContext context) {
    final read = library.readInList(list);
    final covers = list.issues
        .where((ref) => library.seriesOf(ref.seriesId) != null)
        .take(4)
        .toList();
    return InkPanel(
      onTap: () => context.push<void>(ListPage(id: list.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (covers.isNotEmpty) ...[
            SizedBox(
              height: 112,
              child: Row(
                spacing: 6,
                children: [
                  for (var i = 0; i < 4; i++)
                    Expanded(
                      child: i < covers.length
                          ? ComicCover(
                              series: library.seriesOf(covers[i].seriesId)!,
                              issue: covers[i].issue,
                              isCompact: true,
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          Text(list.name, style: context.text.titleLarge),
          if (list.description.isNotEmpty)
            Text(
              list.description,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: list.issues.isEmpty ? 0 : read / list.issues.length,
            minHeight: 8,
            backgroundColor: context.colors.outlineVariant,
          ),
          const SizedBox(height: 6),
          Text(
            list.issues.isEmpty
                ? 'No issues yet'
                : '$read of ${list.issues.length} read',
            style: context.text.labelMedium,
          ),
        ],
      ),
    );
  }
}

class ListFormSheet extends StatefulWidget {
  const ListFormSheet({super.key, this.list});

  final ReadingList? list;

  @override
  State<ListFormSheet> createState() => _ListFormSheetState();
}

class _ListFormSheetState extends State<ListFormSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.list?.name);
  late final _description = TextEditingController(
    text: widget.list?.description,
  );

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final lists = context.read<CollectionCubit<ReadingList>>();
    final list = ReadingList(
      id: widget.list?.id ?? newId(),
      name: _name.text.trim(),
      description: _description.text.trim(),
      issues: widget.list?.issues ?? const [],
    );
    widget.list == null ? lists.add(list) : lists.update(list);
    final navigator = Navigator.of(context)..pop();
    if (widget.list == null) {
      navigator.push<void>(
        MaterialPageRoute(builder: (_) => ListPage(id: list.id)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.list == null ? 'New reading list' : 'Edit list',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        TextFormField(
          controller: _description,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Description'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save list')),
      ],
    ),
  );
}
