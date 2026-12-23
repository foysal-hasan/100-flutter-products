import 'package:wanderly/core/core.dart';

import '../../domain/destination.dart';
import '../../domain/planner.dart';
import '../../domain/trip.dart';
import '../widgets/kinds.dart';

/// Creates an activity, or edits [activity]. Pops with the result.
class ActivitySheet extends StatefulWidget {
  const ActivitySheet({
    super.key,
    required this.trip,
    this.day = 0,
    this.suggestedStart,
    this.activity,
    this.place,
    this.placeCost,
  });

  final Trip trip;
  final int day;

  /// Free slot in minutes after midnight; null when the day is full.
  final int? suggestedStart;
  final Activity? activity;

  /// Prefills the form from a destination guide.
  final Place? place;

  /// Price of [place] in the trip currency.
  final double? placeCost;

  @override
  State<ActivitySheet> createState() => _ActivitySheetState();
}

class _ActivitySheetState extends State<ActivitySheet> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.activity?.title ?? widget.place?.name,
  );
  late final _cost = TextEditingController(
    text: (widget.activity?.cost ?? widget.placeCost ?? 0).toStringAsFixed(0),
  );
  late final _note = TextEditingController(text: widget.activity?.note);
  late int _day = widget.activity?.day ?? widget.day;
  late ActivityKind _kind =
      widget.activity?.kind ?? widget.place?.kind ?? ActivityKind.sight;
  late int _duration =
      widget.activity?.duration ?? widget.place?.duration ?? 60;
  late int _start = widget.activity?.minutes ?? widget.suggestedStart ?? 600;

  @override
  void dispose() {
    _title.dispose();
    _cost.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _start ~/ 60, minute: _start % 60),
    );
    if (picked != null && mounted) {
      setState(() => _start = picked.hour * 60 + picked.minute);
    }
  }

  Activity get _draft => Activity(
    id: widget.activity?.id ?? newId(),
    day: _day,
    minutes: _start,
    duration: _duration,
    title: _title.text.trim(),
    kind: _kind,
    cost: double.tryParse(_cost.text) ?? 0,
    note: _note.text.trim(),
    done: widget.activity?.done ?? false,
  );

  void _save() {
    if (_form.currentState!.validate()) context.pop(_draft);
  }

  @override
  Widget build(BuildContext context) {
    final clash = widget.trip.activities.where(_draft.clashesWith).firstOrNull;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          Text(
            widget.activity == null ? 'Add activity' : 'Edit activity',
            style: context.text.titleLarge,
          ),
          TextFormField(
            key: const ValueKey('activityTitle'),
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'What are you doing?'),
            validator: Validators.required,
          ),
          ChoiceChips<ActivityKind>(
            values: ActivityKind.values,
            selected: _kind,
            labelOf: (k) => k.label,
            onSelected: (k) => setState(() => _kind = k),
          ),
          ChoiceChips<int>(
            values: [for (var i = 0; i < widget.trip.days; i++) i],
            selected: _day,
            labelOf: (d) => 'Day ${d + 1}',
            onSelected: (d) => setState(() => _day = d),
          ),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.schedule_rounded),
                  label: Text(clockOf(_start)),
                ),
              ),
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _duration,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Length'),
                  items: [
                    for (final m in {
                      15,
                      30,
                      45,
                      60,
                      90,
                      120,
                      180,
                      240,
                      300,
                      480,
                      _duration,
                    }.toList()..sort())
                      DropdownMenuItem(value: m, child: Text(durationLabel(m))),
                  ],
                  onChanged: (m) => setState(() => _duration = m ?? _duration),
                ),
              ),
            ],
          ),
          if (clash != null)
            Row(
              spacing: 8,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 20,
                  color: context.colors.error,
                ),
                Expanded(
                  child: Text(
                    'Overlaps with ${clash.title} at ${clockOf(clash.minutes)}',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              ],
            ),
          TextFormField(
            controller: _cost,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Estimated cost',
              suffixText: widget.trip.currency,
            ),
            validator: Validators.number(min: 0, max: 1000000),
          ),
          TextFormField(
            controller: _note,
            minLines: 1,
            maxLines: 4,
            maxLength: 300,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              counterText: '',
            ),
          ),
          FilledButton(onPressed: _save, child: const Text('Save activity')),
        ],
      ),
    );
  }
}
