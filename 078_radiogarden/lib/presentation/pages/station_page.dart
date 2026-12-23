import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';
import '../cubits/tuner_cubit.dart';
import '../widgets/program_tile.dart';
import '../widgets/song_tile.dart';
import '../widgets/station_logo.dart';
import 'station_form_page.dart';

/// Schedule, song log and listening time of one station.
class StationPage extends StatefulWidget {
  const StationPage({super.key, required this.id});

  final String id;

  @override
  State<StationPage> createState() => _StationPageState();
}

class _StationPageState extends State<StationPage> {
  int _dayOffset = 0;

  @override
  Widget build(BuildContext context) {
    final air = context.watchAir();
    final station = air.station(widget.id);
    if (station == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.wifi_tethering_off_rounded,
          title: 'Station is off the air',
        ),
      );
    }
    final now = DateTime.now();
    final schedule = air.schedule(
      DateTime(now.year, now.month, now.day + _dayOffset),
      stationId: station.id,
    );
    final songs = air.recentPlays(station, now);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (station.isCustom)
            IconButton(
              tooltip: 'Edit station',
              onPressed: () =>
                  context.push<void>(StationFormPage(station: station)),
              icon: const Icon(Icons.edit_outlined),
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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          _Header(station: station, air: air),
          if (air.programs.any((p) => p.stationId == station.id)) ...[
            const SectionHeader('Schedule'),
            ChoiceChips<int>(
              values: const [0, 1, 2, 3, 4, 5, 6],
              selected: _dayOffset,
              labelOf: (d) => switch (d) {
                0 => 'Today',
                1 => 'Tomorrow',
                _ => Fmt.weekday(DateTime(now.year, now.month, now.day + d)),
              },
              onSelected: (d) => setState(() => _dayOffset = d),
            ),
            const SizedBox(height: 8),
            for (final slot in schedule)
              ProgramTile(air: air, program: slot.program, at: slot.at),
          ],
          if (songs.isNotEmpty) ...[
            const SectionHeader('What was that song?'),
            for (final (i, play) in songs.indexed)
              SongTile(
                track: play.track,
                station: station,
                isSaved: air.isSaved(play.track),
                detail: i == 0 ? 'playing now' : Fmt.time(play.at),
              ),
          ],
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.station, required this.air});

  final Station station;
  final Airwaves air;

  @override
  Widget build(BuildContext context) {
    final tuner = context.watch<TunerCubit>();
    final isPlaying =
        tuner.state.isPlaying &&
        FmBand.stationAt(tuner.state.frequency, air.stations)?.id == station.id;
    final heard = air.sessions
        .where((s) => s.stationId == station.id)
        .fold<int>(0, (sum, s) => sum + s.seconds);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            StationLogo(station: station, size: 104),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(station.name, style: context.text.headlineSmall),
                  const SizedBox(height: 4),
                  Text(
                    '${station.megahertz} FM, ${station.city}',
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.tertiary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    station.genre,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (station.tagline.isNotEmpty)
          Text(station.tagline, style: context.text.bodyLarge),
        if (heard > 0)
          Text(
            'You have listened for ${describeSeconds(heard)}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () =>
                isPlaying ? tuner.stop() : context.playStation(station),
            icon: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            ),
            label: Text(isPlaying ? 'Pause' : 'Listen live'),
          ),
        ),
      ],
    );
  }
}
