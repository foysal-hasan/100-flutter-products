import 'package:calmspace/core/core.dart';

import '../../domain/meditation.dart';
import '../../domain/wellbeing.dart';
import 'mood_style.dart';

/// Records or edits a mood check-in.
class CheckInSheet extends StatefulWidget {
  const CheckInSheet({super.key, this.checkIn, this.feeling});

  final CheckIn? checkIn;

  /// Preselected feeling for a new check-in.
  final Mood? feeling;

  @override
  State<CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends State<CheckInSheet> {
  late int? _level = widget.checkIn?.level;
  late final Set<Mood> _feelings = {
    ...?widget.checkIn?.feelings,
    ?widget.feeling,
  };
  late final _note = TextEditingController(text: widget.checkIn?.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final cubit = context.read<CollectionCubit<CheckIn>>();
    final value = CheckIn(
      id: widget.checkIn?.id ?? newId(),
      date: widget.checkIn?.date ?? DateTime.now(),
      level: _level!,
      feelings: [
        for (final m in Mood.values)
          if (_feelings.contains(m)) m,
      ],
      note: _note.text.trim(),
    );
    widget.checkIn == null ? cubit.add(value) : cubit.update(value);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('How is it right now?', style: context.text.headlineSmall),
      const SizedBox(height: Gap.xl),
      LevelPicker(
        value: _level,
        onChanged: (level) => setState(() => _level = level),
      ),
      const SizedBox(height: Gap.xl),
      Wrap(
        spacing: Gap.sm,
        runSpacing: Gap.sm,
        children: [
          for (final mood in Mood.values)
            FilterChip(
              avatar: Icon(
                moodIcon(mood),
                size: 18,
                color: _feelings.contains(mood)
                    ? context.colors.onPrimary
                    : context.colors.onSurfaceVariant,
              ),
              label: Text(
                mood.label,
                style: TextStyle(
                  color: _feelings.contains(mood)
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
              ),
              selected: _feelings.contains(mood),
              onSelected: (on) => setState(
                () => on ? _feelings.add(mood) : _feelings.remove(mood),
              ),
            ),
        ],
      ),
      const SizedBox(height: Gap.lg),
      TextField(
        controller: _note,
        minLines: 2,
        maxLines: 4,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'What is going on?'),
      ),
      const SizedBox(height: Gap.lg),
      FilledButton(
        onPressed: _level == null ? null : _save,
        child: const Text('Save check-in'),
      ),
    ],
  );
}
