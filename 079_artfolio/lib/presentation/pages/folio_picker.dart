import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';

/// Sheet that files a work in collections, with quick creation.
class FolioPicker extends StatefulWidget {
  const FolioPicker({super.key, required this.artworkId});

  final String artworkId;

  @override
  State<FolioPicker> createState() => _FolioPickerState();
}

class _FolioPickerState extends State<FolioPicker> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _create() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    context.read<CollectionCubit<Folio>>().add(
      Folio(id: newId(), name: name, note: '', artworkIds: [widget.artworkId]),
    );
    _name.clear();
  }

  @override
  Widget build(BuildContext context) {
    final folios = context.watchGallery().folios;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Save to', style: context.text.titleLarge),
        const SizedBox(height: 6),
        for (final folio in folios)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(folio.name),
            subtitle: Text('${folio.artworkIds.length} works'),
            value: folio.artworkIds.contains(widget.artworkId),
            onChanged: (_) => context.read<CollectionCubit<Folio>>().update(
              folio.toggle(widget.artworkId),
            ),
          ),
        const SizedBox(height: 10),
        TextField(
          controller: _name,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (_) => _create(),
          decoration: InputDecoration(
            hintText: 'New collection',
            counterText: '',
            suffixIcon: IconButton(
              tooltip: 'Create collection',
              onPressed: _create,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
        ),
      ],
    );
  }
}
