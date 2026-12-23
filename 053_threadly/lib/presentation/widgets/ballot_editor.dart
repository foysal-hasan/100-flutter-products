import 'package:threadly/core/core.dart';

import '../../domain/ballot.dart';

/// Text controllers and length of a poll being written.
class BallotDraft {
  final options = [TextEditingController(), TextEditingController()];
  Duration length = Ballot.lengths[1].$2;

  List<String> get labels => [for (final o in options) o.text.trim()];

  void dispose() {
    for (final option in options) {
      option.dispose();
    }
  }
}

class BallotEditor extends StatefulWidget {
  const BallotEditor({super.key, required this.draft, required this.onRemove});

  final BallotDraft draft;
  final VoidCallback onRemove;

  @override
  State<BallotEditor> createState() => _BallotEditorState();
}

class _BallotEditorState extends State<BallotEditor> {
  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    return Container(
      margin: const EdgeInsets.only(left: 48, bottom: 12),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      decoration: BoxDecoration(
        border: Border.all(color: context.colors.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, option) in draft.options.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextField(
                controller: option,
                maxLength: 30,
                decoration: InputDecoration(
                  hintText: 'Option ${i + 1}',
                  counterText: '',
                  isDense: true,
                ),
              ),
            ),
          if (draft.options.length < Ballot.maxOptions)
            TextButton.icon(
              onPressed: () =>
                  setState(() => draft.options.add(TextEditingController())),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add option'),
            ),
          Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4, right: 10),
                child: Text('Open for'),
              ),
              DropdownButton<Duration>(
                value: draft.length,
                underline: const SizedBox.shrink(),
                items: [
                  for (final (label, value) in Ballot.lengths)
                    DropdownMenuItem(value: value, child: Text(label)),
                ],
                onChanged: (v) => setState(() => draft.length = v!),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Remove poll',
                onPressed: widget.onRemove,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
