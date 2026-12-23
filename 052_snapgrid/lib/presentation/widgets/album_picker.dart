import 'package:snapgrid/core/core.dart';

import '../../domain/album.dart';
import '../cubits/albums_cubit.dart';

/// Asks for an album name. Returns null when cancelled.
Future<String?> askAlbumName(BuildContext context, {Album? album}) =>
    showDialog<String>(context: context, builder: (_) => _NameDialog(album));

/// Adds [postId] to, or removes it from, the user's albums.
Future<void> showAlbumPicker(BuildContext context, String postId) =>
    context.sheet<void>((_) => _AlbumPicker(postId));

class _AlbumPicker extends StatelessWidget {
  const _AlbumPicker(this.postId);

  final String postId;

  Future<void> _create(BuildContext context) async {
    final cubit = context.read<AlbumsCubit>();
    final name = await askAlbumName(context);
    if (name != null) await cubit.create(name, postId: postId);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<AlbumsCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Save to album', style: context.text.titleLarge),
        const SizedBox(height: 8),
        for (final album in cubit.items.where((a) => !a.isDefault))
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(album.name),
            subtitle: Text('${album.postIds.length} saved'),
            value: album.postIds.contains(postId),
            onChanged: (_) => cubit.toggleIn(album.id, postId),
          ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.add_rounded, color: context.colors.primary),
          title: const Text('New album'),
          onTap: () => _create(context),
        ),
      ],
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog(this.album);

  final Album? album;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.album?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.album == null ? 'New album' : 'Rename album'),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _name,
        autofocus: true,
        maxLength: 30,
        textCapitalization: TextCapitalization.sentences,
        validator: (v) => validateAlbumName(
          v,
          context.read<AlbumsCubit>().items,
          id: widget.album?.id,
        ),
        decoration: const InputDecoration(labelText: 'Album name'),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => context.pop<void>(),
        child: const Text('Cancel'),
      ),
      TextButton(
        onPressed: () {
          if (_form.currentState!.validate()) context.pop(_name.text.trim());
        },
        child: const Text('Save'),
      ),
    ],
  );
}
