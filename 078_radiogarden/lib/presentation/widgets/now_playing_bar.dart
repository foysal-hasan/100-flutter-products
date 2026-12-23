import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';
import '../cubits/tuner_cubit.dart';
import 'station_logo.dart';

/// Playback strip above the tab bar; hidden while the radio is off.
class NowPlayingBar extends StatelessWidget {
  const NowPlayingBar({super.key});

  @override
  Widget build(BuildContext context) {
    final tuner = context.watch<TunerCubit>();
    if (!tuner.state.isPlaying) return const SizedBox.shrink();
    final air = context.watchAir();
    final station = FmBand.stationAt(tuner.state.frequency, air.stations);
    if (station == null) return const SizedBox.shrink();
    final now = DateTime.now();
    return Material(
      color: context.colors.surfaceContainerHigh,
      child: InkWell(
        onTap: () => AppShell.goTo(context, 0),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              StationLogo(station: station, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      station.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      air.playing(station, now)?.track.title ??
                          air.onAir(station.id, now)?.program.title ??
                          station.tagline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Pause',
                onPressed: tuner.stop,
                icon: const Icon(Icons.pause_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
