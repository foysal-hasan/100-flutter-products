import 'package:radiogarden/core/core.dart';

import '../../domain/fm_band.dart';
import '../../domain/station.dart';
import '../cubits/air_actions.dart';
import '../cubits/tuner_cubit.dart';
import '../pages/station_page.dart';
import 'station_logo.dart';

/// Station with frequency and a play button; the row opens its page.
class StationTile extends StatelessWidget {
  const StationTile({super.key, required this.station, this.subtitle});

  final Station station;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final tuner = context.watch<TunerCubit>();
    final isPlaying =
        tuner.state.isPlaying &&
        (tuner.state.frequency - station.frequency).abs() < FmBand.lockRange;
    return InkWell(
      onTap: () => context.push<void>(StationPage(id: station.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            StationLogo(station: station),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    station.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    subtitle ??
                        '${station.megahertz}, ${station.genre}, '
                            '${station.city}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: isPlaying ? 'Pause' : 'Play ${station.name}',
              onPressed: () =>
                  isPlaying ? tuner.stop() : context.playStation(station),
              icon: Icon(
                isPlaying
                    ? Icons.pause_circle_filled_rounded
                    : Icons.play_circle_outline_rounded,
                size: 34,
                color: context.colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
