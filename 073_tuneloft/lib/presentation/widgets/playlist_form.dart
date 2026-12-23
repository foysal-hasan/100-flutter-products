import 'package:tuneloft/core/core.dart';

import '../../domain/playlist.dart';
import '../music_context.dart';

/// Creates a playlist, or edits [playlist] when given.
class PlaylistForm extends StatefulWidget {
  const PlaylistForm({
    super.key,
    this.playlist,
    this.initialTrackIds = const [],
    this.suggestedName,
  });

  final Playlist? playlist;
  final List<String> initialTrackIds;
  final String? suggestedName;

  @override
  State<PlaylistForm> createState() => _PlaylistFormState();
}

class _PlaylistFormState extends State<PlaylistForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(
    text: widget.playlist?.name ?? widget.suggestedName,
  );
  late final _description = TextEditingController(
    text: widget.playlist?.description,
  );

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final cubit = context.store<Playlist>();
    final base =
        widget.playlist ??
        Playlist(id: newId(), name: '', trackIds: widget.initialTrackIds);
    final next = base.copyWith(
      name: _name.text.trim(),
      description: _description.text.trim(),
    );
    widget.playlist == null ? cubit.add(next) : cubit.update(next);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.playlist == null ? 'New playlist' : 'Edit playlist',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Rainy window',
          ),
          validator: (v) => Playlist.validateName(
            v,
            context.store<Playlist>().items,
            editingId: widget.playlist?.id,
          ),
        ),
        const SizedBox(height: Gap.sm),
        TextFormField(
          controller: _description,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Description (optional)',
          ),
        ),
        const SizedBox(height: Gap.md),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    ),
  );
}
