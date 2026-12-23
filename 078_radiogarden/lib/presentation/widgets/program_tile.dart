import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';
import '../pages/program_page.dart';

/// One episode with a record button. Past episodes are dimmed.
class ProgramTile extends StatelessWidget {
  const ProgramTile({
    super.key,
    required this.air,
    required this.program,
    required this.at,
    this.showStation = false,
  });

  final Airwaves air;
  final Program program;
  final DateTime at;
  final bool showStation;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final end = at.add(Duration(minutes: program.durationMinutes));
    final isLive = !at.isAfter(now) && end.isAfter(now);
    final isOver = !end.isAfter(now);
    final recording = air.recordingOf(program, at);
    final stationName = air.station(program.stationId)?.name ?? 'Off air';
    return Opacity(
      opacity: isOver ? 0.45 : 1,
      child: InkWell(
        onTap: () => context.push<void>(ProgramPage(id: program.id)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              SizedBox(
                width: 54,
                child: Text(
                  Fmt.time(at),
                  style: context.text.titleMedium?.copyWith(
                    color: isLive ? context.colors.tertiary : null,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      program.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      isLive
                          ? '${showStation ? '$stationName,' : 'On air'} '
                                'until ${Fmt.time(end)}'
                          : showStation
                          ? '$stationName, '
                                '${program.host}'
                          : 'With ${program.host}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: isLive
                            ? context.colors.tertiary
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (air.isFollowed(program.id))
                Icon(
                  Icons.notifications_active_rounded,
                  size: 18,
                  color: context.colors.primary,
                ),
              IconButton(
                tooltip: recording == null
                    ? 'Record ${program.title}'
                    : 'Recording set',
                onPressed: isOver || recording != null
                    ? null
                    : () => context.recordEpisode(program, at),
                icon: Icon(
                  recording == null
                      ? Icons.radio_button_unchecked_rounded
                      : Icons.fiber_manual_record_rounded,
                  color: recording == null ? null : context.colors.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
