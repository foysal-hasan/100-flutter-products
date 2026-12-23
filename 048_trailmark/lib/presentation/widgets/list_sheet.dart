import 'package:trailmark/core/core.dart';

import '../../domain/trail.dart';

/// Adds a trail to lists or creates a new one.
class ListSheet extends StatefulWidget {
  const ListSheet({super.key, required this.trail});

  final Trail trail;

  @override
  State<ListSheet> createState() => _ListSheetState();
}

class _ListSheetState extends State<ListSheet> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _create() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    context.read<CollectionCubit<TrailList>>().add(
      TrailList(id: newId(), name: name, trailIds: [widget.trail.id]),
    );
    _name.clear();
  }

  @override
  Widget build(BuildContext context) {
    final lists = context.watch<CollectionCubit<TrailList>>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Save ${widget.trail.name}', style: context.text.titleLarge),
        const SizedBox(height: Gap.sm),
        for (final list in lists.items)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(list.name),
            subtitle: Text('${list.trailIds.length} trails'),
            value: list.trailIds.contains(widget.trail.id),
            onChanged: (_) => lists.update(list.toggle(widget.trail.id)),
          ),
        const SizedBox(height: Gap.md),
        TextField(
          controller: _name,
          maxLength: 30,
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (_) => _create(),
          decoration: InputDecoration(
            labelText: 'New list',
            suffixIcon: IconButton(
              tooltip: 'Create list',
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
