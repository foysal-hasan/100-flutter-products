import 'package:radiogarden/core/core.dart';

import '../cubits/air_actions.dart';
import '../widgets/program_tile.dart';
import '../widgets/station_tile.dart';

/// Programme details, follow switch and the next episodes to record.
class ProgramPage extends StatelessWidget {
  const ProgramPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final air = context.watchAir();
    final program = air.program(id);
    final station = program == null ? null : air.station(program.stationId);
    if (program == null || station == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.mic_off_rounded,
          title: 'Programme not found',
        ),
      );
    }
    final now = DateTime.now();
    final isFollowed = air.isFollowed(id);
    final live = program.airingSince(now);
    final episodes = <DateTime>[];
    var after = now;
    while (episodes.length < 5) {
      after = program.nextStart(after);
      episodes.add(after);
    }
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Text(program.title, style: context.text.headlineLarge),
          const SizedBox(height: 12),
          Row(
            children: [
              Avatar(program.host, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Hosted by ${program.host}',
                  style: context.text.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            program.description,
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Row(
              children: [
                Icon(Icons.schedule_rounded, color: context.colors.tertiary),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(program.daysLabel, style: context.text.titleMedium),
                      Text('${program.timeLabel}, your time'),
                    ],
                  ),
                ),
                if (live != null)
                  Pill('On air', color: context.colors.tertiary),
              ],
            ),
          ),
          const SizedBox(height: 14),
          isFollowed
              ? OutlinedButton.icon(
                  onPressed: () => context.toggleFollow(program),
                  icon: const Icon(Icons.notifications_active_rounded),
                  label: const Text('Following'),
                )
              : FilledButton.icon(
                  onPressed: () => context.toggleFollow(program),
                  icon: const Icon(Icons.notifications_none_rounded),
                  label: const Text('Follow'),
                ),
          const SectionHeader('Station'),
          StationTile(station: station),
          const SectionHeader('Next episodes'),
          for (final at in episodes) ...[
            Text(
              Fmt.weekday(at),
              style: context.text.labelLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            ProgramTile(air: air, program: program, at: at),
          ],
        ],
      ),
    );
  }
}
