import 'package:museo/core/core.dart';

import '../../domain/tour.dart';
import '../guide_context.dart';
import '../widgets/bits.dart';
import '../widgets/work_tiles.dart';
import 'tour_form_page.dart';

class AlbumPage extends StatelessWidget {
  const AlbumPage({super.key, required this.albumId});

  final String albumId;

  void _delete(BuildContext context, Album album) {
    final cubit = context.read<CollectionCubit<Album>>()..remove(album.id);
    showUndo(context, '${album.name} deleted', () => cubit.add(album));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final albums = context.watch<CollectionCubit<Album>>();
    final album = albums.byId(albumId);
    if (album == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.photo_album_outlined,
          title: 'This album was deleted',
        ),
      );
    }
    final works = context.worksOf(album.works);
    return Scaffold(
      appBar: AppBar(
        title: Text(album.name),
        actions: [
          if (!album.isDefault) ...[
            IconButton(
              tooltip: 'Rename album',
              onPressed: () =>
                  context.sheet<void>((_) => AlbumNameSheet(existing: album)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete album',
              onPressed: () => _delete(context, album),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
        ],
      ),
      bottomNavigationBar: works.length < Tour.minStops
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: OutlinedButton.icon(
                  onPressed: () => context.push<void>(
                    TourFormPage(initialStops: album.works),
                  ),
                  icon: const Icon(Icons.route_rounded, size: 20),
                  label: const Text('Turn into a tour'),
                ),
              ),
            ),
      body: works.isEmpty
          ? const EmptyState(
              icon: Icons.bookmark_border_rounded,
              title: 'Nothing here yet',
              message: 'Use the bookmark on any work to add it.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              children: [
                for (final w in works)
                  WorkRow(
                    w,
                    trailing: IconButton(
                      tooltip: 'Remove ${w.title}',
                      onPressed: () {
                        albums.update(album.toggle(w.id));
                        showUndo(
                          context,
                          '${w.title} removed',
                          () => albums.update(album),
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

/// Creates or renames an album.
class AlbumNameSheet extends StatefulWidget {
  const AlbumNameSheet({super.key, this.existing});

  final Album? existing;

  @override
  State<AlbumNameSheet> createState() => _AlbumNameSheetState();
}

class _AlbumNameSheetState extends State<AlbumNameSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Album>>();
    final existing = widget.existing;
    final album = Album(
      id: existing?.id ?? newId(),
      name: _name.text.trim(),
      works: existing?.works ?? const [],
    );
    existing == null ? cubit.add(album) : cubit.update(album);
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
          widget.existing == null ? 'New album' : 'Rename album',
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
        FilledButton(onPressed: _save, child: const Text('Save album')),
      ],
    ),
  );
}
