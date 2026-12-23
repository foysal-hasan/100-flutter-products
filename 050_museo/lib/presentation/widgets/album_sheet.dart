import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../../domain/tour.dart';

/// Adds a work to albums or creates a new one with it.
class AlbumSheet extends StatefulWidget {
  const AlbumSheet({super.key, required this.artwork});

  final Artwork artwork;

  @override
  State<AlbumSheet> createState() => _AlbumSheetState();
}

class _AlbumSheetState extends State<AlbumSheet> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _create() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    context.read<CollectionCubit<Album>>().add(
      Album(id: newId(), name: name, works: [widget.artwork.id]),
    );
    _name.clear();
  }

  @override
  Widget build(BuildContext context) {
    final albums = context.watch<CollectionCubit<Album>>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Save to', style: context.text.titleLarge),
        const SizedBox(height: Gap.sm),
        for (final album in albums.items)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(album.name),
            subtitle: Text('${album.works.length} works'),
            value: album.works.contains(widget.artwork.id),
            onChanged: (_) => albums.update(album.toggle(widget.artwork.id)),
          ),
        const SizedBox(height: Gap.md),
        TextField(
          controller: _name,
          maxLength: 30,
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (_) => _create(),
          decoration: InputDecoration(
            labelText: 'New album',
            suffixIcon: IconButton(
              tooltip: 'Create album',
              onPressed: _create,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ),
        const SizedBox(height: Gap.sm),
        FilledButton(
          onPressed: () => context.pop<void>(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
