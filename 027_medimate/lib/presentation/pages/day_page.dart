import 'package:medimate/core/core.dart';

import '../../domain/dose.dart';
import '../../domain/dose_book.dart';
import '../cubits/dose_actions.dart';
import '../widgets/dose_list.dart';
import '../widgets/layout.dart';
import '../widgets/med_context.dart';
import '../widgets/pill_art.dart';

/// Review and correct one day.
class DayPage extends StatelessWidget {
  const DayPage({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final book = context.book;
    final doses = book.forDay(day);
    final taken = doses.where((d) => d.state == DoseState.taken).length;
    final extras = [
      for (final med in book.medications)
        if (med.isAsNeeded)
          for (final log in book.logs)
            if (log.medicationId == med.id && log.day.isSameDay(day))
              (med, log),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(Fmt.pattern('EEEE, d MMMM', day))),
      body: doses.isEmpty && extras.isEmpty
          ? const EmptyState(
              icon: Icons.event_available_rounded,
              title: 'Nothing planned',
              message: 'No doses were scheduled on this day.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                if (doses.isNotEmpty) ...[
                  Text(
                    '$taken of ${doses.length} taken',
                    style: context.text.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap a dose to correct it.',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                DoseList(doses: doses),
                if (extras.isNotEmpty)
                  const SectionHeader(
                    'When needed',
                    padding: EdgeInsets.only(top: 8, bottom: 12),
                  ),
                for (final (med, DoseLog log) in extras)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InfoRow(
                      leading: PillArt.of(med),
                      title: med.name,
                      subtitle: [
                        context.prefs.clockOf(log.at),
                        if (log.note.isNotEmpty) log.note,
                      ].join(', '),
                      trailing: IconButton(
                        tooltip: 'Remove dose',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => DoseActions(context).undo(log),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
