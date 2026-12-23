import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../../domain/note_query.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/note_actions.dart';
import '../widgets/note_grid.dart';
import '../widgets/selection_bar.dart';
import 'inkpad_settings_page.dart';
import 'search_page.dart';
import 'templates_page.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  Set<String> _selected = const {};

  void _toggle(Note note) => setState(
    () => _selected = _selected.contains(note.id)
        ? _selected.difference({note.id})
        : {..._selected, note.id},
  );

  @override
  Widget build(BuildContext context) {
    final all = context.watch<CollectionCubit<Note>>().state.items;
    final prefs = context.watch<PrefsCubit>();
    final notes = NoteQuery(
      sort: prefs.state.sort,
    ).apply(all).where((n) => !n.isJournal).toList();
    final chosen = notes.where((n) => _selected.contains(n.id)).toList();
    final ids = {for (final n in chosen) n.id};
    return PopScope(
      canPop: chosen.isEmpty,
      onPopInvokedWithResult: (_, _) => setState(() => _selected = const {}),
      child: Scaffold(
        appBar: chosen.isEmpty
            ? null
            : SelectionBar(
                notes: chosen,
                onDone: () => setState(() => _selected = const {}),
                onSelectAll: () =>
                    setState(() => _selected = {for (final n in notes) n.id}),
              ),
        floatingActionButton: chosen.isEmpty
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FloatingActionButton.small(
                    heroTag: 'from_template',
                    tooltip: 'From template',
                    backgroundColor: context.colors.surfaceContainerLowest,
                    foregroundColor: context.colors.onSurface,
                    onPressed: () => context.push<void>(const TemplatesPage()),
                    child: const Icon(Icons.dashboard_customize_outlined),
                  ),
                  const SizedBox(height: 10),
                  FloatingActionButton(
                    heroTag: 'new_note',
                    tooltip: 'New note',
                    onPressed: context.writeNote,
                    child: const Icon(Icons.edit_rounded),
                  ),
                ],
              )
            : null,
        body: SafeArea(
          top: chosen.isEmpty,
          child: Column(
            children: [
              if (chosen.isEmpty) _TopBar(prefs: prefs),
              Expanded(
                child: CollectionView<Note>(
                  builder: (context, _) => _NoteSections(
                    notes: notes,
                    selected: ids,
                    onSelect: _toggle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoteSections extends StatelessWidget {
  const _NoteSections({
    required this.notes,
    required this.selected,
    required this.onSelect,
  });

  final List<Note> notes;
  final Set<String> selected;
  final ValueChanged<Note> onSelect;

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return const EmptyState(
        icon: Icons.edit_note_rounded,
        title: 'A blank page awaits',
        message: 'Tap the pencil to write your first note.',
      );
    }
    final pinned = notes.where((n) => n.pinned).toList();
    final others = notes.where((n) => !n.pinned).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 140),
      children: [
        if (pinned.isNotEmpty) ...[
          const SectionHeader(
            'Pinned',
            padding: EdgeInsets.only(top: Gap.md, bottom: Gap.md),
          ),
          NoteGrid(notes: pinned, selected: selected, onSelect: onSelect),
        ],
        if (others.isNotEmpty) ...[
          SectionHeader(pinned.isEmpty ? 'Notes' : 'Others'),
          NoteGrid(notes: others, selected: selected, onSelect: onSelect),
        ],
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.prefs});

  final PrefsCubit prefs;

  @override
  Widget build(BuildContext context) {
    final name = context.select((AccountCubit c) => c.state.user?.name) ?? '';
    final grid = prefs.state.grid;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Material(
        color: context.colors.surfaceContainerLowest,
        shape: StadiumBorder(
          side: BorderSide(color: context.colors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push<void>(const SearchPage()),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 3, 6, 3),
            child: Row(
              children: [
                const Icon(Icons.search_rounded, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Search notes',
                    maxLines: 1,
                    style: context.text.bodyLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: grid ? 'List view' : 'Grid view',
                  onPressed: () =>
                      prefs.save(prefs.state.copyWith(grid: !grid)),
                  icon: Icon(
                    grid
                        ? Icons.view_agenda_outlined
                        : Icons.grid_view_outlined,
                    size: 21,
                  ),
                ),
                PopupMenuButton<NoteSort>(
                  tooltip: 'Sort notes',
                  initialValue: prefs.state.sort,
                  onSelected: (sort) =>
                      prefs.save(prefs.state.copyWith(sort: sort)),
                  icon: const Icon(Icons.sort_rounded, size: 22),
                  itemBuilder: (_) => [
                    for (final sort in NoteSort.values)
                      PopupMenuItem(value: sort, child: Text(sort.label)),
                  ],
                ),
                IconButton(
                  tooltip: 'Settings',
                  onPressed: () =>
                      context.push<void>(const InkpadSettingsPage()),
                  icon: Avatar(name, size: 30),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
