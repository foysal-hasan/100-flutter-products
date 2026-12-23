import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../widgets/art_canvas.dart';
import '../widgets/art_frame.dart';
import 'folio_form.dart';

class FoliosPage extends StatelessWidget {
  const FoliosPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Collections'),
      actions: [
        IconButton(
          tooltip: 'New collection',
          onPressed: () => context.sheet<void>((_) => const FolioForm()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: CollectionView<Folio>(
      empty: EmptyState(
        icon: Icons.collections_bookmark_outlined,
        title: 'Start a collection',
        message: 'Group works for a room, a mood or a future show.',
        actionLabel: 'New collection',
        onAction: () => context.sheet<void>((_) => const FolioForm()),
      ),
      builder: (context, folios) {
        final gallery = context.watchGallery();
        final liked = [
          for (final like in gallery.likes) ?gallery.artwork(like.id),
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            if (liked.isNotEmpty)
              _FolioCard(
                name: 'Liked by you',
                note: '',
                works: liked,
                page: const LikedPage(),
              ),
            for (final folio in folios)
              _FolioCard(
                name: folio.name,
                note: folio.note,
                works: gallery.resolve(folio.artworkIds),
                page: FolioPage(id: folio.id),
              ),
          ],
        );
      },
    ),
  );
}

class _FolioCard extends StatelessWidget {
  const _FolioCard({
    required this.name,
    required this.note,
    required this.works,
    required this.page,
  });

  final String name;
  final String note;
  final List<Artwork> works;
  final Widget page;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 26),
    child: InkWell(
      onTap: () => context.push<void>(page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 178,
            child: works.isEmpty
                ? ColoredBox(
                    color: context.colors.outlineVariant,
                    child: const Center(child: Icon(Icons.image_outlined)),
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 4,
                    children: [
                      Expanded(flex: 2, child: ArtCanvas(works.first.recipe)),
                      if (works.length > 1)
                        Expanded(
                          child: Column(
                            spacing: 4,
                            children: [
                              for (final work in works.skip(1).take(2))
                                Expanded(child: ArtCanvas(work.recipe)),
                            ],
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: Text(name, style: context.text.titleLarge)),
              Text('${works.length}', style: context.text.titleMedium),
            ],
          ),
          if (note.isNotEmpty)
            Text(
              note,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    ),
  );
}

/// Every liked work.
class LikedPage extends StatelessWidget {
  const LikedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final gallery = context.watchGallery();
    final works = [for (final like in gallery.likes) ?gallery.artwork(like.id)];
    return Scaffold(
      appBar: AppBar(title: const Text('Liked by you')),
      body: works.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No likes yet',
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: ArtWall(gallery: gallery, works: works),
            ),
    );
  }
}

/// Works of one collection; drag to reorder, swipe to remove.
class FolioPage extends StatelessWidget {
  const FolioPage({super.key, required this.id});

  final String id;

  void _delete(BuildContext context, Folio folio) {
    final folios = context.read<CollectionCubit<Folio>>()..remove(folio.id);
    context
      ..undoable('${folio.name} deleted', () => folios.add(folio))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final gallery = context.watchGallery();
    final folio = gallery.folios.where((f) => f.id == id).firstOrNull;
    if (folio == null) return Scaffold(appBar: AppBar());
    final cubit = context.read<CollectionCubit<Folio>>();
    final works = gallery.resolve(folio.artworkIds);
    return Scaffold(
      appBar: AppBar(
        title: Text(folio.name),
        actions: [
          IconButton(
            tooltip: 'Edit collection',
            onPressed: () =>
                context.sheet<void>((_) => FolioForm(folio: folio)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete collection',
            onPressed: () => _delete(context, folio),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: works.isEmpty
          ? const EmptyState(
              icon: Icons.bookmark_add_outlined,
              title: 'Nothing collected yet',
              message: 'Use the bookmark on any work to add it here.',
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 28),
              header: folio.note.isEmpty
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        folio.note,
                        style: context.text.bodyLarge?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
              itemCount: works.length,
              onReorderItem: (from, to) {
                final ids = [for (final w in works) w.id];
                ids.insert(to, ids.removeAt(from));
                cubit.update(folio.copyWith(artworkIds: ids));
              },
              itemBuilder: (context, i) => Dismissible(
                key: ValueKey(works[i].id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: context.colors.tertiary,
                  child: Icon(
                    Icons.bookmark_remove_outlined,
                    color: context.colors.onTertiary,
                  ),
                ),
                onDismissed: (_) {
                  cubit.update(folio.toggle(works[i].id));
                  context.undoable(
                    'Removed from ${folio.name}',
                    () => cubit.update(folio),
                  );
                },
                child: ArtRow(
                  work: works[i],
                  subtitle: gallery.artistName(works[i].artistId),
                  trailing: ReorderableDragStartListener(
                    index: i,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.drag_handle_rounded),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
