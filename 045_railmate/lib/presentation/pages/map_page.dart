import 'package:railmate/core/core.dart';

import '../../domain/live.dart';
import '../../domain/network.dart';
import '../rail_context.dart';
import '../widgets/network_map.dart';
import 'station_page.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  String? _lineId;

  @override
  Widget build(BuildContext context) {
    final lines = context.watch<LineCubit>().items;
    final trains = context.watch<TrainCubit>().items;
    final now = DateTime.now();
    final line = lines.where((l) => l.id == _lineId).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Network')),
      body: CollectionView<Station>(
        builder: (context, stations) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            AppCard(
              padding: const EdgeInsets.all(10),
              child: InteractiveViewer(
                maxScale: 3,
                child: NetworkMap(
                  stations: stations,
                  lines: lines,
                  highlight: line?.stationIds ?? const [],
                  highlightColors: [
                    if (line != null)
                      for (var i = 1; i < line.stationIds.length; i++)
                        Color(line.color),
                  ],
                  onSelected: (s) =>
                      context.push<void>(StationPage(stationId: s.id)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap a station for its trains, or a line to follow it.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            for (final l in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _LineRow(
                  line: l,
                  isSelected: l.id == _lineId,
                  worst: _worstDelay(l, trains, now),
                  onTap: () =>
                      setState(() => _lineId = l.id == _lineId ? null : l.id),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Longest delay among the trains of [line] that run right now.
  int _worstDelay(RailLine line, List<Train> trains, DateTime now) {
    var worst = 0;
    for (final t in trains.where((t) => t.lineId == line.id && t.runsOn(now))) {
      final live = LiveTrain.of(t, now, now);
      if (live.isRunning && live.delay > worst) worst = live.delay;
    }
    return worst;
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow({
    required this.line,
    required this.isSelected,
    required this.worst,
    required this.onTap,
  });

  final RailLine line;
  final bool isSelected;
  final int worst;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    color: isSelected ? Color(line.color).withValues(alpha: 0.12) : null,
    onTap: onTap,
    child: Row(
      children: [
        Container(
          width: 30,
          height: 12,
          decoration: BoxDecoration(
            color: Color(line.color),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(line.name, style: context.text.titleSmall),
              Text(
                '${context.stationName(line.stationIds.first)} to '
                '${context.stationName(line.stationIds.last)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Pill(
          worst == 0 ? 'Good service' : 'Up to $worst min late',
          color: worst == 0 ? const Color(0xFF15803D) : const Color(0xFFD97706),
        ),
      ],
    ),
  );
}
