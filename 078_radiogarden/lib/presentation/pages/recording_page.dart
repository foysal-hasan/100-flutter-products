import 'dart:async';
import 'dart:math' as math;

import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';
import '../cubits/tuner_cubit.dart';
import '../widgets/station_tile.dart';

/// Plays a finished recording and remembers the position.
class RecordingPage extends StatefulWidget {
  const RecordingPage({super.key, required this.id});

  final String id;

  @override
  State<RecordingPage> createState() => _RecordingPageState();
}

class _RecordingPageState extends State<RecordingPage> {
  late final CollectionCubit<Recording> _recordings = context.read();
  late int _position = _recordings.byId(widget.id)?.positionSeconds ?? 0;
  Timer? _timer;
  int _speed = 1;

  @override
  void dispose() {
    _timer?.cancel();
    _save();
    super.dispose();
  }

  void _save() {
    final recording = _recordings.byId(widget.id);
    if (recording != null && recording.positionSeconds != _position) {
      _recordings.update(recording.at(_position));
    }
  }

  void _toggle(int length) {
    if (_timer != null) {
      _pause();
      return;
    }
    context.read<TunerCubit>().stop();
    if (_position >= length) _position = 0;
    setState(
      () => _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _position = math.min(_position + _speed, length));
        if (_position == length) _pause();
      }),
    );
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _timer = null);
    _save();
  }

  void _seek(int seconds, int length) =>
      setState(() => _position = seconds.clamp(0, length));

  @override
  Widget build(BuildContext context) {
    final air = context.watchAir();
    final recording = air.recordings
        .where((r) => r.id == widget.id)
        .firstOrNull;
    if (recording == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.mic_off_rounded,
          title: 'Recording not found',
        ),
      );
    }
    final length = recording.durationMinutes * 60;
    final station = air.station(recording.stationId);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Text(recording.title, style: context.text.headlineMedium),
          const SizedBox(height: 4),
          Text(
            'Recorded ${Fmt.weekday(recording.startsAt)} at '
            '${Fmt.time(recording.startsAt)}, '
            '${recording.megabytes.round()} MB',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            height: 130,
            child: CustomPaint(
              painter: _WaveformPainter(
                seed: recording.startsAt.hashCode,
                progress: _position / length,
                played: context.colors.tertiary,
                rest: context.colors.outline,
              ),
            ),
          ),
          Slider(
            value: _position.toDouble(),
            max: length.toDouble(),
            onChanged: (v) => _seek(v.round(), length),
            onChangeEnd: (_) => _save(),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(Fmt.clock(Duration(seconds: _position))),
              Text('-${Fmt.clock(Duration(seconds: length - _position))}'),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              TextButton(
                onPressed: () => setState(() => _speed = _speed % 3 + 1),
                child: Text('${_speed}x'),
              ),
              IconButton(
                tooltip: 'Back 30 seconds',
                iconSize: 34,
                onPressed: () => _seek(_position - 30, length),
                icon: const Icon(Icons.replay_30_rounded),
              ),
              IconButton.filled(
                tooltip: _timer == null ? 'Play recording' : 'Pause recording',
                iconSize: 40,
                padding: const EdgeInsets.all(16),
                onPressed: () => _toggle(length),
                icon: Icon(
                  _timer == null
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                ),
              ),
              IconButton(
                tooltip: 'Forward 30 seconds',
                iconSize: 34,
                onPressed: () => _seek(_position + 30, length),
                icon: const Icon(Icons.forward_30_rounded),
              ),
              IconButton(
                tooltip: 'Delete recording',
                onPressed: () {
                  _timer?.cancel();
                  _recordings.remove(recording.id);
                  context
                    ..undoable(
                      'Recording deleted',
                      () => _recordings.add(recording),
                    )
                    ..pop<void>();
                },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          if (station != null) ...[
            const SectionHeader('From'),
            StationTile(station: station),
          ],
        ],
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  const _WaveformPainter({
    required this.seed,
    required this.progress,
    required this.played,
    required this.rest,
  });

  final int seed;
  final double progress;
  final Color played;
  final Color rest;

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(seed);
    final count = size.width ~/ 6;
    for (var i = 0; i < count; i++) {
      final swell = 0.35 + 0.3 * math.sin(i / count * math.pi * 5).abs();
      final h = size.height * (swell * (0.4 + random.nextDouble() * 0.9));
      final x = (i + 0.5) * size.width / count;
      canvas.drawLine(
        Offset(x, (size.height - h) / 2),
        Offset(x, (size.height + h) / 2),
        Paint()
          ..color = i / count <= progress ? played : rest
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) =>
      old.progress != progress || old.played != played;
}
