import 'package:meetcircle/core/core.dart';

/// Edits the list of things the group needs.
class BringEditor extends StatefulWidget {
  const BringEditor({super.key, required this.items, required this.onChanged});

  final List<String> items;
  final ValueChanged<List<String>> onChanged;

  @override
  State<BringEditor> createState() => _BringEditorState();
}

class _BringEditorState extends State<BringEditor> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final label = _input.text.trim();
    if (label.isEmpty) return;
    if (widget.items.any((i) => i.toLowerCase() == label.toLowerCase())) {
      context.toast('Already on the list');
    } else {
      widget.onChanged([...widget.items, label]);
    }
    _input.clear();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionHeader('Things to bring'),
      TextField(
        controller: _input,
        maxLength: 40,
        onSubmitted: (_) => _add(),
        decoration: InputDecoration(
          hintText: 'Folding chairs, snacks, speaker',
          counterText: '',
          suffixIcon: IconButton(
            tooltip: 'Add item',
            onPressed: _add,
            icon: const Icon(Icons.add_rounded),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        children: [
          for (final item in widget.items)
            InputChip(
              label: Text(item),
              onDeleted: () => widget.onChanged(
                widget.items.where((i) => i != item).toList(),
              ),
            ),
        ],
      ),
    ],
  );
}
