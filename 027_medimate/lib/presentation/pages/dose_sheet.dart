import 'package:medimate/core/core.dart';

import '../../domain/dose.dart';
import '../../domain/dose_book.dart';
import '../../domain/medication.dart';
import '../cubits/dose_actions.dart';
import '../widgets/layout.dart';
import '../widgets/med_context.dart';
import '../widgets/pill_art.dart';
import 'medication_page.dart';

/// Records one planned dose with another time or a reason, or reverts it.
class DoseSheet extends StatefulWidget {
  const DoseSheet({super.key, required this.dose});

  final PlannedDose dose;

  @override
  State<DoseSheet> createState() => _DoseSheetState();
}

class _DoseSheetState extends State<DoseSheet> {
  static const _reasons = [
    'Forgot',
    'Felt unwell',
    'Side effect',
    'Ran out',
    'Told to stop',
  ];

  final _note = TextEditingController();
  bool _isSkipping = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _record(DoseStatus status, {DateTime? at}) {
    DoseActions(
      context,
    ).record(widget.dose, status, at: at, note: _note.text.trim());
    context.pop<void>();
  }

  Future<void> _takeAt() async {
    final now = DateTime.now();
    final dose = widget.dose;
    final time = await showTimePicker(
      context: context,
      helpText: 'When was it taken?',
      initialTime: TimeOfDay.fromDateTime(dose.at.isAfter(now) ? now : dose.at),
    );
    if (time == null || !mounted) return;
    final at = DateTime(
      dose.day.year,
      dose.day.month,
      dose.day.day,
      time.hour,
      time.minute,
    );
    if (at.isAfter(now)) return context.toast('That time is still to come');
    _record(DoseStatus.taken, at: at);
  }

  @override
  Widget build(BuildContext context) {
    final dose = widget.dose;
    final med = dose.medication;
    final log = dose.log;
    final prefs = context.prefs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            PillArt.of(med, size: 64),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(med.name, style: context.text.headlineSmall),
                  Text('${med.strength} ${med.form.label.toLowerCase()}'),
                ],
              ),
            ),
            Pill(
              stateLabel(dose.state),
              color: stateColor(context, dose.state),
            ),
          ],
        ),
        const SizedBox(height: 20),
        MetricGrid(
          columns: 2,
          metrics: [
            Metric(
              label: Fmt.weekday(dose.day),
              value: prefs.clock(dose.minutes),
            ),
            Metric(
              label: med.meal.label,
              value: formatQuantity(med.quantity, med.form),
            ),
          ],
        ),
        if (med.notes.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(med.notes, style: context.text.bodyMedium),
        ],
        const SizedBox(height: 22),
        if (log != null) ...[
          Text(
            '${log.isTaken ? 'Taken' : 'Skipped'} ${Fmt.dayMonth(log.at)} at ${prefs.clockOf(log.at)}'
            '${log.note.isEmpty ? '' : '\n${log.note}'}',
            style: context.text.titleMedium,
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () {
              DoseActions(context).undo(log);
              context.pop<void>();
            },
            icon: const Icon(Icons.undo_rounded),
            label: const Text('Mark as not taken'),
          ),
        ] else if (_isSkipping) ...[
          Text('Why skip it?', style: context.text.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final reason in _reasons)
                ActionChip(
                  label: Text(reason),
                  onPressed: () => setState(() => _note.text = reason),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Reason (optional)'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => _record(DoseStatus.skipped),
            child: const Text('Skip this dose'),
          ),
        ] else ...[
          FilledButton.icon(
            onPressed: () => _record(DoseStatus.taken),
            icon: const Icon(Icons.check_rounded),
            label: Text(
              dose.day.isSameDay(DateTime.now()) ? 'Take now' : 'Taken on time',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _takeAt,
                  child: const Text('Other time'),
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => setState(() => _isSkipping = true),
                  child: const Text('Skip'),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context
            ..pop<void>()
            ..push<void>(MedicationPage(medicationId: med.id)),
          child: const Text('Medication details'),
        ),
      ],
    );
  }
}
