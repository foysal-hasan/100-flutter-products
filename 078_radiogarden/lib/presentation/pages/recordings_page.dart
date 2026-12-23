import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';
import '../cubits/radio_prefs.dart';
import '../widgets/station_logo.dart';
import 'record_form_page.dart';
import 'recording_page.dart';

class RecordingsPage extends StatelessWidget {
  const RecordingsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Recordings')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.push<void>(const RecordFormPage()),
      icon: const Icon(Icons.fiber_manual_record_rounded),
      label: const Text('Set recording'),
    ),
    body: CollectionView<Recording>(
      empty: const EmptyState(
        icon: Icons.fiber_manual_record_outlined,
        title: 'Nothing recorded',
        message: 'Record a programme from the guide, or set your own times.',
      ),
      builder: (context, recordings) {
        final air = context.watchAir();
        final now = DateTime.now();
        final pending =
            recordings
                .where((r) => r.statusAt(now) != RecordingStatus.ready)
                .toList()
              ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
        final ready =
            recordings
                .where((r) => r.statusAt(now) == RecordingStatus.ready)
                .toList()
              ..sort((a, b) => b.startsAt.compareTo(a.startsAt));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          children: [
            _StorageBar(recordings: recordings),
            if (pending.isNotEmpty) const SectionHeader('Coming up'),
            for (final r in pending) _RecordingTile(air: air, recording: r),
            if (ready.isNotEmpty) const SectionHeader('Ready to play'),
            for (final r in ready) _RecordingTile(air: air, recording: r),
          ],
        );
      },
    ),
  );
}

class _StorageBar extends StatelessWidget {
  const _StorageBar({required this.recordings});

  final List<Recording> recordings;

  @override
  Widget build(BuildContext context) {
    final limit = context.watch<RadioPrefsCubit>().state.storageMegabytes;
    final used = recordings.fold<double>(0, (sum, r) => sum + r.megabytes);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${used.round()} MB', style: context.text.headlineSmall),
          Text(
            'used or reserved, of $limit MB',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: (used / limit).clamp(0, 1),
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            color: used > limit * 0.9
                ? context.colors.error
                : context.colors.primary,
            backgroundColor: context.colors.outlineVariant,
          ),
        ],
      ),
    );
  }
}

class _RecordingTile extends StatelessWidget {
  const _RecordingTile({required this.air, required this.recording});

  final Airwaves air;
  final Recording recording;

  @override
  Widget build(BuildContext context) {
    final station = air.station(recording.stationId);
    final status = recording.statusAt(DateTime.now());
    final isReady = status == RecordingStatus.ready;
    final heard = recording.positionSeconds / (recording.durationMinutes * 60);
    return Dismissible(
      key: ValueKey(recording.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: context.colors.error,
        child: Icon(
          Icons.delete_outline_rounded,
          color: context.colors.onError,
        ),
      ),
      onDismissed: (_) {
        final cubit = context.read<CollectionCubit<Recording>>()
          ..remove(recording.id);
        context.undoable(
          isReady ? 'Recording deleted' : 'Recording cancelled',
          () => cubit.add(recording),
        );
      },
      child: InkWell(
        onTap: () => context.push<void>(
          isReady
              ? RecordingPage(id: recording.id)
              : RecordFormPage(recording: recording),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              if (station != null) StationLogo(station: station),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recording.title, style: context.text.titleMedium),
                    Text(
                      '${Fmt.weekday(recording.startsAt)} at '
                      '${Fmt.time(recording.startsAt)}, '
                      '${recording.durationMinutes} min',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    if (isReady && heard > 0) ...[
                      const SizedBox(height: 7),
                      LinearProgressIndicator(
                        value: heard.clamp(0, 1),
                        borderRadius: BorderRadius.circular(4),
                        backgroundColor: context.colors.outlineVariant,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              isReady
                  ? Icon(
                      Icons.play_circle_outline_rounded,
                      size: 32,
                      color: context.colors.primary,
                    )
                  : Icon(
                      status == RecordingStatus.recording
                          ? Icons.fiber_manual_record_rounded
                          : Icons.schedule_rounded,
                      color: context.colors.error,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
