import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import '../../domain/note_query.dart';
import 'note_visuals.dart';

class QuerySheet extends StatefulWidget {
  const QuerySheet({super.key, required this.initial});

  final NoteQuery initial;

  @override
  State<QuerySheet> createState() => _QuerySheetState();
}

class _QuerySheetState extends State<QuerySheet> {
  late NoteQuery _query = widget.initial;

  void _set(NoteQuery query) => setState(() => _query = query);

  Set<T> _toggle<T>(Set<T> values, T value) =>
      values.contains(value) ? values.difference({value}) : {...values, value};

  @override
  Widget build(BuildContext context) {
    final notebooks = context.watch<CollectionCubit<Notebook>>().state.items;
    final labels = labelCounts(
      context.watch<CollectionCubit<Note>>().state.items,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Filter notes', style: context.text.titleLarge),
        const _Heading('Notebook'),
        ChoiceChips<String?>(
          values: [null, for (final n in notebooks) n.id],
          selected: _query.notebookId,
          labelOf: (id) =>
              id == null ? 'Any' : notebooks.firstWhere((n) => n.id == id).name,
          onSelected: (id) => _set(_query.copyWith(notebookId: () => id)),
        ),
        if (labels.isNotEmpty) ...[
          const _Heading('Labels, all of'),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final label in labels.keys)
                ToggleChip(
                  label: label,
                  selected: _query.labels.contains(label),
                  onTap: () => _set(
                    _query.copyWith(labels: _toggle(_query.labels, label)),
                  ),
                ),
            ],
          ),
        ],
        const _Heading('Colour'),
        ColorDots(
          selected: _query.colors,
          onTap: (c) =>
              _set(_query.copyWith(colors: _toggle(_query.colors, c))),
        ),
        const _Heading('Sort by'),
        ChoiceChips<NoteSort>(
          values: NoteSort.values,
          selected: _query.sort,
          labelOf: (s) => s.label,
          onSelected: (s) => _set(_query.copyWith(sort: s)),
        ),
        const SizedBox(height: Gap.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Unfinished checklists only'),
          value: _query.withTasks,
          onChanged: (v) => _set(_query.copyWith(withTasks: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('With a reminder only'),
          value: _query.withReminder,
          onChanged: (v) => _set(_query.copyWith(withReminder: v)),
        ),
        const SizedBox(height: Gap.md),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.pop(
                  NoteQuery(text: _query.text, status: _query.status),
                ),
                child: const Text('Clear'),
              ),
            ),
            const SizedBox(width: Gap.md),
            Expanded(
              child: FilledButton(
                onPressed: () => context.pop(_query),
                child: const Text('Apply'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Gap.lg, bottom: 10),
    child: Text(label, style: context.text.titleSmall),
  );
}
