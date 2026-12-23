import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../../domain/alerts.dart';
import '../cubits/air_actions.dart';
import '../cubits/radio_prefs.dart';
import '../cubits/tuner_cubit.dart';
import '../widgets/dial.dart';
import '../widgets/on_air_card.dart';
import '../widgets/station_logo.dart';
import '../widgets/visualizer.dart';
import 'inbox_page.dart';
import 'presets_page.dart';
import 'settings_page.dart';

class TunerPage extends StatelessWidget {
  const TunerPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('RadioDial'),
      actions: [
        const _InboxButton(),
        IconButton(
          tooltip: 'Settings',
          onPressed: () => context.push<void>(const RadioSettingsPage()),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    body: CollectionView<Station>(
      builder: (context, stations) {
        final tuner = context.watch<TunerCubit>();
        final state = tuner.state;
        final station = FmBand.stationAt(state.frequency, stations);
        void seek({required bool up}) {
          final next = FmBand.seek(state.frequency, stations, up: up);
          if (next != null) tuner.tune(next.frequency, next);
        }

        return ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 24),
          children: [
            _Readout(
              frequency: state.frequency,
              signal: FmBand.signal(state.frequency, stations),
              sleep: state.sleepRemaining,
            ),
            const SizedBox(height: 8),
            Dial(
              frequency: state.frequency,
              stations: stations,
              onChanged: (f) =>
                  tuner.tune(f, FmBand.stationAt(FmBand.clamp(f), stations)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  Visualizer(
                    active: state.isPlaying,
                    noise: station == null,
                    color: station == null
                        ? context.colors.outline
                        : context.colors.primary,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton(
                        tooltip: 'Seek down',
                        iconSize: 36,
                        onPressed: () => seek(up: false),
                        icon: const Icon(Icons.fast_rewind_rounded),
                      ),
                      IconButton.filled(
                        tooltip: state.isPlaying ? 'Pause' : 'Play',
                        iconSize: 42,
                        padding: const EdgeInsets.all(18),
                        onPressed: () => tuner.togglePlay(station),
                        icon: Icon(
                          state.isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Seek up',
                        iconSize: 36,
                        onPressed: () => seek(up: true),
                        icon: const Icon(Icons.fast_forward_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  OnAirCard(station: station),
                  _Presets(stations: stations, current: station),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _InboxButton extends StatelessWidget {
  const _InboxButton();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<RadioPrefsCubit>().state;
    final count = alertsFor(
      context.watchAir(),
      now: DateTime.now(),
      aheadHours: prefs.aheadHours,
      limitMegabytes: prefs.storageMegabytes,
      dismissed: prefs.dismissed,
    ).length;
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({
    required this.frequency,
    required this.signal,
    required this.sleep,
  });

  final double frequency;
  final double signal;
  final Duration? sleep;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(
        frequency.toStringAsFixed(1),
        style: context.text.displayLarge?.copyWith(fontSize: 88, height: 1),
      ),
      const SizedBox(height: 6),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'FM',
            style: context.text.titleSmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            label: 'Signal ${(signal * 100).round()} percent',
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 3,
              children: [
                for (var bar = 0; bar < 5; bar++)
                  Container(
                    width: 5,
                    height: 6.0 + bar * 3,
                    decoration: BoxDecoration(
                      color: signal > bar / 5
                          ? context.colors.tertiary
                          : context.colors.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
          ),
          if (sleep != null) ...[
            const SizedBox(width: 14),
            const Icon(Icons.bedtime_rounded, size: 16),
            const SizedBox(width: 4),
            Text(Fmt.clock(sleep!), style: context.text.titleSmall),
          ],
        ],
      ),
    ],
  );
}

class _Presets extends StatelessWidget {
  const _Presets({required this.stations, required this.current});

  final List<Station> stations;
  final Station? current;

  @override
  Widget build(BuildContext context) {
    final presets = Presets.of(stations);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          'Presets',
          actionLabel: 'Arrange',
          onAction: () => context.push<void>(const PresetsPage()),
        ),
        if (presets.isEmpty)
          Text(
            'Tune to a station and star it to keep it here.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        LayoutBuilder(
          builder: (context, box) => Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final (i, s) in presets.indexed)
                SizedBox(
                  width: (box.maxWidth - 10) / 2,
                  child: _PresetButton(
                    number: i + 1,
                    station: s,
                    isCurrent: s.id == current?.id,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PresetButton extends StatelessWidget {
  const _PresetButton({
    required this.number,
    required this.station,
    required this.isCurrent,
  });

  final int number;
  final Station station;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceContainerLow,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(
        width: isCurrent ? 2 : 1,
        color: isCurrent
            ? context.colors.tertiary
            : context.colors.outlineVariant,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      key: ValueKey('preset_${station.id}'),
      onTap: () => context.playStation(station),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            StationLogo(station: station, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(station.megahertz, style: context.text.titleMedium),
                  Text(
                    station.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
