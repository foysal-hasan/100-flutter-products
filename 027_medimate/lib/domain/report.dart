import 'package:medimate/core/core.dart';

import 'care.dart';
import 'dose_book.dart';
import 'medication.dart';

/// Plain-text summary of [days] days to bring to an appointment. It repeats
/// what was recorded and draws no conclusions.
String buildReport({
  required String personName,
  required DoseBook book,
  required Iterable<Measurement> measurements,
  required String personId,
  required int days,
}) {
  final now = book.now;
  final from = DateTime(now.year, now.month, now.day - days + 1);
  final lines = <String>[
    'Medication summary for $personName',
    '${Fmt.date(from)} to ${Fmt.date(now)}',
    '',
    'MEDICATIONS',
  ];
  for (final med in book.medications) {
    final own = DoseBook(
      medications: [med],
      logs: book.logs,
      now: now,
      graceMinutes: book.graceMinutes,
    );
    final share = own.adherence(end: now, days: days);
    final asNeeded = own.logs
        .where((l) => l.isTaken && !l.at.isBefore(from))
        .length;
    lines.add(
      '- ${med.name} ${med.strength}, ${formatQuantity(med.quantity, med.form)}, ${describeRepeat(med).toLowerCase()}'
      '${med.isAsNeeded
          ? ': taken $asNeeded times'
          : share == null
          ? ': no doses planned'
          : ': ${Fmt.percent(share)} of planned doses taken'}'
      '${med.isPaused ? ' (paused)' : ''}',
    );
  }
  final skips =
      book.logs
          .where(
            (l) => !l.isTaken && l.note.isNotEmpty && !l.day.isBefore(from),
          )
          .toList()
        ..sort((a, b) => b.at.compareTo(a.at));
  if (skips.isNotEmpty) {
    lines.addAll(['', 'SKIPPED DOSES WITH A REASON']);
    for (final log in skips) {
      final med = book.medications.firstWhere((m) => m.id == log.medicationId);
      lines.add('- ${Fmt.dayMonth(log.day)} ${med.name}: ${log.note}');
    }
  }
  final readings = <String>[];
  for (final kind in MeasureKind.values) {
    final all = readingsOf(
      measurements,
      kind,
      personId,
    ).where((m) => !m.at.isBefore(from)).toList();
    if (all.isEmpty) continue;
    readings.add(
      '- ${kind.label} (${kind.unit}): latest ${all.first.display} on ${Fmt.dayMonth(all.first.at)}, ${all.length} readings',
    );
  }
  if (readings.isNotEmpty) lines.addAll(['', 'MEASUREMENTS', ...readings]);
  return lines.join('\n');
}
