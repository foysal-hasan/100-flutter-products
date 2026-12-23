import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';
import '../pages/station_page.dart';
import 'song_tile.dart';
import 'station_logo.dart';

/// Station, programme progress and current song for the tuned frequency.
class OnAirCard extends StatelessWidget {
  const OnAirCard({super.key, required this.station});

  final Station? station;

  @override
  Widget build(BuildContext context) {
    final station = this.station;
    if (station == null) {
      return AppCard(
        child: Text(
          'Only static here. Drag the dial or seek to the next station.',
          textAlign: TextAlign.center,
          style: context.text.bodyLarge,
        ),
      );
    }
    final now = DateTime.now();
    final air = context.watchAir();
    final live = air.onAir(station.id, now);
    final next = air.upNext(station.id, now);
    final play = air.playing(station, now);
    return AppCard(
      onTap: () => context.push<void>(StationPage(id: station.id)),
      padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StationLogo(station: station, size: 58),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(station.name, style: context.text.titleLarge),
                    Text(
                      '${station.genre} from ${station.city}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: station.isPreset ? 'Remove preset' : 'Save preset',
                onPressed: () => context.togglePreset(station),
                icon: Icon(
                  station.isPreset
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: station.isPreset ? context.colors.tertiary : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (live != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _LiveProgress(
                program: live.program,
                elapsed: now.difference(live.since),
              ),
            )
          else if (next != null)
            Text(
              'Non-stop ${station.genre.toLowerCase()} until '
              '${next.program.title} at ${Fmt.time(next.at)}',
              style: context.text.bodyMedium,
            ),
          if (play != null) ...[
            const SizedBox(height: 6),
            SongTile(
              track: play.track,
              station: station,
              isSaved: air.isSaved(play.track),
              detail: 'playing now',
            ),
          ],
        ],
      ),
    );
  }
}

class _LiveProgress extends StatelessWidget {
  const _LiveProgress({required this.program, required this.elapsed});

  final Program program;
  final Duration elapsed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '${program.title} with ${program.host}',
        style: context.text.titleSmall,
      ),
      const SizedBox(height: 8),
      LinearProgressIndicator(
        value: elapsed.inMinutes / program.durationMinutes,
        minHeight: 5,
        borderRadius: BorderRadius.circular(5),
        color: context.colors.tertiary,
        backgroundColor: context.colors.outlineVariant,
      ),
      const SizedBox(height: 6),
      Text(
        program.timeLabel,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}
