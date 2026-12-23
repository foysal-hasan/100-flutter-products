import 'package:medimate/core/core.dart';

import '../../domain/dose_book.dart';
import '../../domain/medication.dart';
import '../cubits/dose_actions.dart';
import '../widgets/fields.dart';
import '../widgets/med_context.dart';
import '../widgets/pill_art.dart';

/// Records an as-needed dose and shows the limits the user entered.
class AsNeededSheet extends StatefulWidget {
  const AsNeededSheet({super.key, required this.medication});

  final Medication medication;

  @override
  State<AsNeededSheet> createState() => _AsNeededSheetState();
}

class _AsNeededSheetState extends State<AsNeededSheet> {
  final _note = TextEditingController();
  DateTime _at = DateTime.now();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(AsNeededStatus status) async {
    if (status.nextAt != null) {
      final confirmed = await context.confirm(
        title: 'Record it anyway?',
        message:
            'This is outside the limit you entered for ${widget.medication.name}.',
        action: 'Record',
      );
      if (!confirmed || !mounted) return;
    }
    final saved = DoseActions(
      context,
    ).logAsNeeded(widget.medication, at: _at, note: _note.text.trim());
    context.pop<void>();
    await saved;
  }

  @override
  Widget build(BuildContext context) {
    final med = widget.medication;
    final prefs = context.prefs;
    final status = asNeededStatus(med, context.doseLogs, _at);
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
                  Text(
                    '${med.strength}, ${formatQuantity(med.quantity, med.form)}',
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        AsNeededSummary(medication: med, status: status),
        const SizedBox(height: 18),
        DateTimeField(
          label: 'Taken',
          value: _at,
          lastDate: DateTime.now(),
          onChanged: (value) => setState(() => _at = value),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Reason (optional)'),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () => _save(status),
          child: Text(
            status.nextAt == null
                ? 'Record dose'
                : 'Before ${prefs.clockOf(status.nextAt!)}: record anyway',
          ),
        ),
      ],
    );
  }
}

/// Last dose, count in 24 hours and the user's own limit.
class AsNeededSummary extends StatelessWidget {
  const AsNeededSummary({
    super.key,
    required this.medication,
    required this.status,
  });

  final Medication medication;
  final AsNeededStatus status;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final next = status.nextAt;
    final limits = [
      if (medication.minHoursBetween != null)
        '${medication.minHoursBetween} hours apart',
      if (medication.maxPerDay != null)
        'at most ${medication.maxPerDay} in 24 hours',
    ].join(', ');
    final tone = next == null ? context.colors.primary : context.colors.error;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            next == null
                ? '${status.lastDay} recorded in the last 24 hours'
                : 'Your limit is clear again ${next.isSameDay(DateTime.now()) ? 'at' : '${Fmt.weekday(next)} at'} ${prefs.clockOf(next)}',
            style: context.text.titleSmall?.copyWith(color: tone),
          ),
          const SizedBox(height: 4),
          Text(
            [
              status.lastTakenAt == null
                  ? 'Never recorded.'
                  : 'Last: ${Fmt.weekday(status.lastTakenAt!)} at ${prefs.clockOf(status.lastTakenAt!)}.',
              if (limits.isNotEmpty) 'You entered: $limits.',
            ].join(' '),
            style: context.text.bodySmall,
          ),
        ],
      ),
    );
  }
}
