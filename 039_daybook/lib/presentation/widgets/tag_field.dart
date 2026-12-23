import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';
import '../diary_context.dart';

/// Tag input with suggestions from tags already in use.
class TagField extends StatefulWidget {
  const TagField({super.key, required this.tags, required this.onChanged});

  final List<String> tags;
  final ValueChanged<List<String>> onChanged;

  @override
  State<TagField> createState() => _TagFieldState();
}

class _TagFieldState extends State<TagField> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add(String raw) {
    final tag = normaliseTag(raw);
    _input.clear();
    if (tag != null && !widget.tags.contains(tag)) {
      widget.onChanged([...widget.tags, tag]);
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final typed = normaliseTag(_input.text) ?? '';
    final suggestions = [
      for (final (tag, _) in tagCounts(context.watchEntries()))
        if (!widget.tags.contains(tag) && tag.startsWith(typed)) tag,
    ].take(6);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          key: const ValueKey('tag'),
          controller: _input,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(() {}),
          onSubmitted: _add,
          decoration: InputDecoration(
            hintText: 'Add a tag',
            prefixIcon: const Icon(Icons.tag_rounded),
            suffixIcon: typed.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Add tag',
                    onPressed: () => _add(_input.text),
                    icon: const Icon(Icons.add_rounded),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final tag in widget.tags)
              InputChip(
                label: Text('#$tag'),
                backgroundColor: context.colors.primary.withValues(alpha: 0.12),
                onDeleted: () => widget.onChanged([
                  for (final t in widget.tags)
                    if (t != tag) t,
                ]),
              ),
            for (final tag in suggestions)
              ActionChip(
                label: Text(
                  tag,
                  style: TextStyle(color: context.colors.onSurfaceVariant),
                ),
                onPressed: () => _add(tag),
              ),
          ],
        ),
      ],
    );
  }
}
