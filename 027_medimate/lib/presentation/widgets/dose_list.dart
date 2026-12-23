import 'package:medimate/core/core.dart';

import '../../domain/dose.dart';
import '../../domain/dose_book.dart';
import '../../domain/medication.dart';
import '../cubits/dose_actions.dart';
import '../pages/dose_sheet.dart';
import 'layout.dart';
import 'med_context.dart';
import 'pill_art.dart';

/// Doses of one day, grouped by time with a shared action per group.
class DoseList extends StatelessWidget {
  const DoseList({super.key, required this.doses});

  final List<PlannedDose> doses;

  @override
  Widget build(BuildContext context) {
    final groups = <int, List<PlannedDose>>{};
    for (final dose in doses) {
      (groups[dose.minutes] ??= []).add(dose);
    }
    return Column(
      children: [
        for (final MapEntry(key: minutes, value: group) in groups.entries)
          _TimeGroup(minutes: minutes, doses: group),
      ],
    );
  }
}

class _TimeGroup extends StatelessWidget {
  const _TimeGroup({required this.minutes, required this.doses});

  final int minutes;
  final List<PlannedDose> doses;

  Future<void> _takeAll(BuildContext context, List<PlannedDose> open) async {
    final actions = DoseActions(context);
    final logs = <DoseLog>[];
    for (final dose in open) {
      final log = await actions.record(dose, DoseStatus.taken);
      if (log != null) logs.add(log);
    }
    if (!context.mounted || logs.isEmpty) return;
    context.toastWithUndo('${logs.length} doses taken', () async {
      for (final log in logs) {
        await actions.undo(log);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final open = doses.where((d) => d.isOpen).toList();
    final icon = switch (minutes) {
      < 720 => Icons.wb_twilight_rounded,
      < 1020 => Icons.wb_sunny_rounded,
      < 1260 => Icons.nights_stay_outlined,
      _ => Icons.bedtime_rounded,
    };
    final canTake = open.length > 1 && open.first.state != DoseState.upcoming;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: Column(
          children: [
            SizedBox(
              height: 44,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 6, 0),
                child: Row(
                  children: [
                    Icon(icon, size: 18, color: context.colors.primary),
                    const SizedBox(width: 8),
                    Text(
                      context.prefs.clock(minutes),
                      style: context.text.titleSmall,
                    ),
                    const Spacer(),
                    if (canTake)
                      TextButton(
                        onPressed: () => _takeAll(context, open),
                        child: Text('Take all ${open.length}'),
                      ),
                  ],
                ),
              ),
            ),
            for (final dose in doses) ...[
              const Divider(),
              _DoseTile(dose: dose),
            ],
          ],
        ),
      ),
    );
  }
}

class _DoseTile extends StatelessWidget {
  const _DoseTile({required this.dose});

  final PlannedDose dose;

  Future<void> _take(BuildContext context) async {
    final actions = DoseActions(context);
    final log = await actions.record(dose, DoseStatus.taken);
    if (log == null || !context.mounted) return;
    context.toastWithUndo(
      '${dose.medication.name} taken',
      () => actions.undo(log),
    );
  }

  @override
  Widget build(BuildContext context) {
    final med = dose.medication;
    final color = stateColor(context, dose.state);
    final log = dose.log;
    final details = [
      formatQuantity(med.quantity, med.form),
      if (med.meal != MealTiming.any) med.meal.label.toLowerCase(),
    ].join(', ');
    return InkWell(
      onTap: () => context.sheet<void>((_) => DoseSheet(dose: dose)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        child: Row(
          children: [
            PillArt.of(med),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${med.name} ${med.strength}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      decoration: dose.state == DoseState.skipped
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (dose.state != DoseState.upcoming)
                    Text(
                      log == null
                          ? stateLabel(dose.state)
                          : log.isTaken
                          ? 'Taken at ${context.prefs.clockOf(log.at)}'
                          : [
                              'Skipped',
                              if (log.note.isNotEmpty) log.note,
                            ].join(': '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelMedium?.copyWith(color: color),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (dose.isOpen)
              IconButton.outlined(
                tooltip: 'Take ${med.name}',
                style: IconButton.styleFrom(
                  foregroundColor: context.colors.primary,
                  side: BorderSide(color: context.colors.primary, width: 1.5),
                ),
                onPressed: () => _take(context),
                icon: const Icon(Icons.check_rounded),
              )
            else
              Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(
                  dose.state == DoseState.taken
                      ? Icons.check_circle_rounded
                      : Icons.remove_circle_outline_rounded,
                  color: color,
                  size: 32,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
