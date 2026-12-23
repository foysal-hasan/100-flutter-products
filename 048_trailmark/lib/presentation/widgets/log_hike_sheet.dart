import 'package:trailmark/core/core.dart';

import '../../domain/hike.dart';
import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import 'trail_card.dart';

/// Logs a finished trail or edits an entry. Distance and climb stay fixed.
class LogHikeSheet extends StatefulWidget {
  const LogHikeSheet({super.key, this.trail, this.existing})
    : assert(trail != null || existing != null);

  final Trail? trail;
  final Hike? existing;

  @override
  State<LogHikeSheet> createState() => _LogHikeSheetState();
}

class _LogHikeSheetState extends State<LogHikeSheet> {
  late final _note = TextEditingController(text: widget.existing?.note);
  late double _minutes =
      (widget.existing?.minutes ??
              widget.trail!
                  .estimate(context.read<SettingsCubit>().state.pace)
                  .inMinutes)
          .toDouble()
          .clamp(10, 720);
  late DateTime _date = widget.existing?.date ?? DateTime.now();
  late int _effort = widget.existing?.effort ?? 3;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(DateTime.now().year - 5),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final cubit = context.read<CollectionCubit<Hike>>();
    final existing = widget.existing;
    final trail = widget.trail;
    final saved = existing != null
        ? await cubit.update(
            existing.copyWith(
              minutes: _minutes.round(),
              date: _date,
              effort: _effort,
              note: _note.text.trim(),
            ),
          )
        : await cubit.add(
            Hike(
              id: newId(),
              trailId: trail!.id,
              trailName: trail.name,
              km: trail.km,
              gain: trail.gain,
              summit: trail.summit,
              minutes: _minutes.round(),
              date: _date,
              effort: _effort,
              note: _note.text.trim(),
            ),
          );
    if (!saved || !mounted) return;
    context
      ..pop<void>()
      ..toast(
        existing == null ? '${trail!.name} added to your log' : 'Hike updated',
      );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        widget.existing == null ? 'Log this hike' : 'Edit hike',
        style: context.text.titleLarge,
      ),
      const SizedBox(height: Gap.lg),
      Row(
        children: [
          Expanded(child: Text('Time taken', style: context.text.titleSmall)),
          Text(hours(_minutes.round()), style: context.text.titleLarge),
        ],
      ),
      Slider(
        value: _minutes,
        min: 10,
        max: 720,
        divisions: 142,
        onChanged: (v) => setState(() => _minutes = v),
      ),
      Text('How hard was it?', style: context.text.titleSmall),
      const SizedBox(height: Gap.sm),
      EffortPicker(
        value: _effort,
        onChanged: (v) => setState(() => _effort = v),
      ),
      const SizedBox(height: Gap.lg),
      OutlinedButton.icon(
        onPressed: _pickDate,
        icon: const Icon(Icons.calendar_today_rounded, size: 18),
        label: Text(Fmt.date(_date)),
      ),
      const SizedBox(height: Gap.md),
      TextField(
        controller: _note,
        maxLength: 200,
        maxLines: 2,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Notes'),
      ),
      const SizedBox(height: Gap.sm),
      FilledButton(onPressed: _save, child: const Text('Save hike')),
    ],
  );
}

const effortLabels = ['Easy', 'Light', 'Solid', 'Tough', 'Brutal'];

class EffortPicker extends StatelessWidget {
  const EffortPicker({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => ChoiceChips<int>(
    values: const [1, 2, 3, 4, 5],
    selected: value,
    labelOf: (v) => effortLabels[v - 1],
    onSelected: onChanged,
  );
}
