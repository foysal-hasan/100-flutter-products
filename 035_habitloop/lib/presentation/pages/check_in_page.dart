import 'package:habitloop/core/core.dart';

import '../../domain/insights.dart';
import '../widgets/habit_visuals.dart';

/// Mood and note of a day, above the earlier entries.
class CheckInPage extends StatefulWidget {
  const CheckInPage({super.key, required this.day});

  final DateTime day;

  @override
  State<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> {
  late final CollectionCubit<CheckIn> _cubit = context.read();
  late final CheckIn? _saved = _cubit.byId(CheckIn.idFor(widget.day));
  late final _note = TextEditingController(text: _saved?.note);
  late int? _mood = _saved?.mood;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final checkIn = CheckIn(
      day: widget.day.dateOnly,
      mood: _mood!,
      note: _note.text.trim(),
    );
    _saved == null ? _cubit.add(checkIn) : _cubit.update(checkIn);
    context.pop<void>();
  }

  void _delete() {
    final saved = _saved!;
    _cubit.remove(saved.id);
    context
      ..undoToast('Check-in deleted', () => _cubit.add(saved))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final earlier =
        context
            .watch<CollectionCubit<CheckIn>>()
            .state
            .items
            .where((c) => c.day.isBefore(widget.day) && c.note.isNotEmpty)
            .toList()
          ..sort((a, b) => b.day.compareTo(a.day));
    return Scaffold(
      appBar: AppBar(
        title: Text(Fmt.weekday(widget.day)),
        actions: [
          if (_saved != null)
            IconButton(
              tooltip: 'Delete check-in',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(Gap.lg),
        child: FilledButton(
          onPressed: _mood == null ? null : _save,
          child: const Text('Save check-in'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text('How was the day?', style: context.text.headlineMedium),
          const SizedBox(height: Gap.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var mood = 1; mood <= 5; mood++)
                _MoodButton(
                  mood: mood,
                  selected: mood == _mood,
                  onTap: () => setState(() => _mood = mood),
                ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          TextField(
            controller: _note,
            minLines: 3,
            maxLines: 6,
            maxLength: 280,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'What stood out?',
              alignLabelWithHint: true,
            ),
          ),
          if (earlier.isNotEmpty) const SectionHeader('Earlier'),
          for (final entry in earlier.take(20))
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    moodFaces[entry.mood - 1],
                    color: context.readable(moodColors[entry.mood - 1]),
                  ),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.note, style: context.text.bodyLarge),
                        Text(
                          Fmt.weekday(entry.day),
                          style: context.text.bodySmall?.copyWith(
                            color: context.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MoodButton extends StatelessWidget {
  const _MoodButton({
    required this.mood,
    required this.selected,
    required this.onTap,
  });

  final int mood;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = moodColors[mood - 1];
    return Semantics(
      button: true,
      selected: selected,
      label: moodNames[mood - 1],
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 62,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: selected ? 0.18 : 0),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Icon(
                moodFaces[mood - 1],
                size: 40,
                color: selected ? context.readable(color) : context.muted,
              ),
              const SizedBox(height: 4),
              Text(moodNames[mood - 1], style: context.text.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}
