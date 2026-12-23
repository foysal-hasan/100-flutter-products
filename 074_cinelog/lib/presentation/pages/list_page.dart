import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../../domain/film_list.dart';
import '../film_context.dart';
import '../widgets/film_widgets.dart';
import '../widgets/list_form.dart';
import 'film_picker_page.dart';

class ListPage extends StatelessWidget {
  const ListPage({super.key, required this.listId});

  final String listId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<FilmList>>();
    final list = cubit.byId(listId);
    if (list == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.playlist_remove_rounded,
          title: 'This list was deleted',
        ),
      );
    }
    final films = list.resolve(context.all<Film>());
    final diary = context.diary;
    final progress = list.progress(diary);
    void addFilms() => context.push<void>(FilmPickerPage(listId: list.id));
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Add films',
            onPressed: addFilms,
            icon: const Icon(Icons.add_rounded),
          ),
          IconButton(
            tooltip: 'Edit list',
            onPressed: () =>
                context.sheet<void>((_) => ListForm(existing: list)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete list',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(list, '"${list.name}" deleted'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        buildDefaultDragHandles: false,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(list.name, style: context.text.headlineMedium),
            if (list.description.isNotEmpty) ...[
              const SizedBox(height: Gap.xs),
              Text(list.description, style: context.text.bodyLarge),
            ],
            const SizedBox(height: Gap.lg),
            LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              borderRadius: BorderRadius.circular(6),
              backgroundColor: context.colors.outlineVariant,
            ),
            const SizedBox(height: Gap.sm),
            Text(
              '${films.where((f) => diary.hasSeen(f.id)).length} of '
              '${films.length} seen',
              style: context.text.labelLarge,
            ),
            const SizedBox(height: Gap.md),
          ],
        ),
        footer: films.isEmpty
            ? EmptyState(
                icon: Icons.movie_filter_outlined,
                title: 'An empty reel',
                actionLabel: 'Add films',
                onAction: addFilms,
              )
            : null,
        itemCount: films.length,
        onReorderItem: (from, to) => cubit.update(list.moved(from, to)),
        itemBuilder: (context, i) => FilmRow(
          films[i],
          key: ValueKey(films[i].id),
          lead: list.isRanked
              ? SizedBox(
                  width: 34,
                  child: Text('${i + 1}', style: context.text.titleLarge),
                )
              : null,
          trailing: Row(
            children: [
              if (diary.hasSeen(films[i].id))
                Icon(
                  Icons.check_circle_rounded,
                  size: 20,
                  semanticLabel: 'Seen',
                  color: context.colors.tertiary,
                ),
              IconButton(
                tooltip: 'Remove ${films[i].title}',
                onPressed: () => cubit.update(list.toggled(films[i].id)),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
              if (list.isRanked)
                ReorderableDragStartListener(
                  index: i,
                  child: const Icon(Icons.drag_handle_rounded),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
