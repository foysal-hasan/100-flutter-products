import 'package:moodlight/core/core.dart';

import '../../domain/mood_entry.dart';
import '../widgets/check_in_fields.dart';
import '../widgets/fields.dart';
import '../widgets/mood_context.dart';
import '../widgets/mood_face.dart';
import 'activities_page.dart';

/// Adds a check-in at [at], or edits [entry].
class CheckInPage extends StatefulWidget {
  const CheckInPage({
    super.key,
    required this.at,
    this.entry,
    this.mood = Mood.okay,
  });

  final DateTime at;
  final MoodEntry? entry;
  final Mood mood;

  @override
  State<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> {
  late final MoodEntry? _old = widget.entry;
  late Mood _mood = _old?.mood ?? widget.mood;
  late final Set<String> _emotions = {...?_old?.emotions};
  late final Set<String> _activities = {...?_old?.activities};
  late final _note = TextEditingController(text: _old?.note);
  late int? _energy = _old?.energy;
  late double? _sleep = _old?.sleepHours;
  late DateTime _at = widget.at;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final entry = MoodEntry(
      id: _old?.id ?? newId(),
      at: _at,
      mood: _mood,
      activities: _activities.toList(),
      emotions: _emotions.toList(),
      note: _note.text.trim(),
      energy: _energy,
      sleepHours: _sleep,
      isFavorite: _old?.isFavorite ?? false,
    );
    final cubit = context.read<CollectionCubit<MoodEntry>>();
    context.pop<void>();
    await (_old == null ? cubit.add(entry) : cubit.update(entry));
  }

  void _toggle(Set<String> set, String value) =>
      setState(() => set.contains(value) ? set.remove(value) : set.add(value));

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final color = context.moodColor(_mood);
    // Words already chosen stay visible after the mood changes.
    final words = {...emotionsByMood[_mood]!, ..._emotions};
    return Scaffold(
      appBar: AppBar(title: Text(_old == null ? 'Check in' : 'Edit check-in')),
      bottomNavigationBar: BottomAction(
        label: 'Save check-in',
        onPressed: _save,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            padding: const EdgeInsets.fromLTRB(10, 22, 10, 14),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Column(
              children: [
                MoodFace(_mood, size: 104),
                const SizedBox(height: 18),
                MoodPicker(
                  selected: _mood,
                  size: 40,
                  onSelected: (mood) => setState(() => _mood = mood),
                ),
              ],
            ),
          ),
          const FieldLabel('Which words fit?'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final word in words)
                _ToggleChip(
                  label: word,
                  isOn: _emotions.contains(word),
                  onTap: () => _toggle(_emotions, word),
                ),
            ],
          ),
          Row(
            children: [
              const Expanded(child: FieldLabel('What did you do?')),
              TextButton(
                onPressed: () => context.push<void>(const ActivitiesPage()),
                child: const Text('Edit list'),
              ),
            ],
          ),
          ActivityGrid(
            selected: _activities,
            onToggle: (id) => _toggle(_activities, id),
          ),
          if (prefs.tracksEnergy) ...[
            const FieldLabel('Energy'),
            EnergyBar(
              value: _energy,
              onChanged: (value) =>
                  setState(() => _energy = value == _energy ? null : value),
            ),
          ],
          if (prefs.tracksSleep) ...[
            FieldLabel(
              _sleep == null
                  ? 'Sleep last night'
                  : 'Sleep last night: ${_sleep!.toStringAsFixed(1)} h',
            ),
            Slider(
              value: _sleep ?? 7,
              min: 3,
              max: 12,
              divisions: 18,
              label: '${_sleep ?? 7} h',
              activeColor: _sleep == null ? context.colors.outline : null,
              onChanged: (value) => setState(() => _sleep = value),
            ),
          ],
          const FieldLabel('Note'),
          TextField(
            controller: _note,
            minLines: 4,
            maxLines: 10,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Anything worth remembering?',
            ),
          ),
          const SizedBox(height: 16),
          DateTimeField(
            label: 'When',
            value: _at,
            lastDate: DateTime.now(),
            onChanged: (at) => setState(() => _at = at),
          ),
        ],
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  const _ToggleChip({
    required this.label,
    required this.isOn,
    required this.onTap,
  });

  final String label;
  final bool isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(
      label,
      style: TextStyle(
        color: isOn ? context.colors.onPrimary : context.colors.onSurface,
      ),
    ),
    selected: isOn,
    onSelected: (_) => onTap(),
  );
}
