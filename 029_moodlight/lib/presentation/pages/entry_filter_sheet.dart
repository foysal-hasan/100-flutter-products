import 'package:moodlight/core/core.dart';

import '../../domain/entry_query.dart';
import '../../domain/mood_entry.dart';
import '../widgets/fields.dart';
import '../widgets/mood_context.dart';
import '../widgets/mood_face.dart';

/// Returns the edited [EntryQuery].
class EntryFilterSheet extends StatefulWidget {
  const EntryFilterSheet({super.key, required this.query});

  final EntryQuery query;

  @override
  State<EntryFilterSheet> createState() => _EntryFilterSheetState();
}

class _EntryFilterSheetState extends State<EntryFilterSheet> {
  late final Set<Mood> _moods = {...widget.query.moods};
  late String? _activityId = widget.query.activityId;
  late bool _onlyNotes = widget.query.onlyNotes;
  late bool _onlyFavorites = widget.query.onlyFavorites;
  late bool _oldestFirst = widget.query.oldestFirst;

  @override
  Widget build(BuildContext context) {
    final activities = context.activities;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Filter entries', style: context.text.headlineSmall),
        const FieldLabel('Mood', top: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final mood in Mood.values)
              InkResponse(
                onTap: () => setState(
                  () => _moods.contains(mood)
                      ? _moods.remove(mood)
                      : _moods.add(mood),
                ),
                child: MoodFace(
                  mood,
                  size: 50,
                  isFaded: _moods.isNotEmpty && !_moods.contains(mood),
                ),
              ),
          ],
        ),
        const FieldLabel('Activity'),
        ChoiceChips<String?>(
          values: [null, for (final a in activities) a.id],
          selected: _activityId,
          labelOf: (id) =>
              activities.where((a) => a.id == id).firstOrNull?.name ?? 'Any',
          onSelected: (id) => setState(() => _activityId = id),
        ),
        const SizedBox(height: 10),
        for (final (title, value, onChanged) in [
          ('With a note', _onlyNotes, (bool on) => _onlyNotes = on),
          ('Starred', _onlyFavorites, (bool on) => _onlyFavorites = on),
          ('Oldest first', _oldestFirst, (bool on) => _oldestFirst = on),
        ])
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(title),
            value: value,
            onChanged: (on) => setState(() => onChanged(on)),
          ),
        const SizedBox(height: 14),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    context.pop(EntryQuery(text: widget.query.text)),
                child: const Text('Reset'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () => context.pop(
                  EntryQuery(
                    text: widget.query.text,
                    moods: _moods,
                    activityId: _activityId,
                    onlyNotes: _onlyNotes,
                    onlyFavorites: _onlyFavorites,
                    oldestFirst: _oldestFirst,
                  ),
                ),
                child: const Text('Show entries'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
