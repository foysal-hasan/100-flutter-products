import 'package:staffly/core/core.dart';

import '../../domain/leave_rules.dart';
import '../../domain/time_entry.dart';
import '../cubits/people_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/person_bits.dart';
import '../widgets/styles.dart';

/// Everyone grouped by where they are now.
class PresencePage extends StatelessWidget {
  const PresencePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final people = context.employees..sort((a, b) => a.name.compareTo(b.name));
    final away = awayOn(now, context.leave);
    final entries = context.timeEntries;
    String detail(String id, Presence presence) {
      if (presence == Presence.away) {
        final leave = away[id]!;
        return 'Back after ${Fmt.dayMonth(leave.end)}';
      }
      final running = entries
          .where((e) => e.employeeId == id && e.isRunning)
          .firstOrNull;
      return running == null
          ? presence.label
          : 'Since ${Fmt.time(running.start)}';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Who is in')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          for (final presence in Presence.values)
            if (people.where((e) => context.presence(e.id) == presence).toList()
                case final group when group.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(top: 16, bottom: 10),
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(presence.icon, size: 20, color: presence.color),
                    Text(
                      '${presence.label} (${group.length})',
                      style: context.text.titleMedium,
                    ),
                  ],
                ),
              ),
              RowGroup(
                children: [
                  for (final e in group)
                    PersonTile(e, subtitle: detail(e.id, presence)),
                ],
              ),
            ],
        ],
      ),
    );
  }
}
