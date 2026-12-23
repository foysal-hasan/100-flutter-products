import 'package:railmate/core/core.dart';

import '../../domain/live.dart';
import '../../domain/network.dart';
import '../cubits/preferences_cubit.dart';
import '../rail_context.dart';
import '../widgets/departure_row.dart';
import 'station_page.dart';
import 'station_picker_page.dart';

/// Departure board of a station, the home station first.
class LivePage extends StatefulWidget {
  const LivePage({super.key});

  @override
  State<LivePage> createState() => _LivePageState();
}

class _LivePageState extends State<LivePage> {
  late String _station = context.read<PreferencesCubit>().state.home;
  String? _lineId;

  Future<void> _pick() async {
    final id = await context.push<String>(
      const StationPickerPage(title: 'Departures from'),
    );
    if (id != null && mounted) {
      setState(() {
        _station = id;
        _lineId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final lines = context
        .watch<LineCubit>()
        .items
        .where((l) => l.stationIds.contains(_station))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Departures'),
        actions: [
          IconButton(
            tooltip: 'Station details',
            onPressed: () =>
                context.push<void>(StationPage(stationId: _station)),
            icon: const Icon(Icons.info_outline_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: CollectionView<Train>(
        builder: (context, trains) {
          final today = departuresFrom(trains, _station, date: now, now: now);
          final tomorrow = DateTime(now.year, now.month, now.day + 1);
          final board = today.isNotEmpty
              ? today
              : departuresFrom(trains, _station, date: tomorrow, now: now);
          final shown = _lineId == null
              ? board
              : board.where((d) => d.train.lineId == _lineId).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF17181C),
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _BoardHeader(stationId: _station, onTap: _pick),
                    if (shown.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No departures on this line',
                          style: context.text.bodyLarge?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ),
                    for (final d in shown)
                      DepartureRow(
                        departure: d,
                        date: today.isNotEmpty ? now.dateOnly : tomorrow,
                      ),
                  ],
                ),
              ),
              if (lines.length > 1) ...[
                const SizedBox(height: 14),
                ChoiceChips<String?>(
                  values: [null, for (final l in lines) l.id],
                  selected: _lineId,
                  labelOf: (id) => id == null
                      ? 'All lines'
                      : lines.firstWhere((l) => l.id == id).name,
                  onSelected: (id) => setState(() => _lineId = id),
                ),
              ],
              if (today.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    'The last train has left. These run tomorrow.',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BoardHeader extends StatelessWidget {
  const _BoardHeader({required this.stationId, required this.onTap});

  final String stationId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.primary,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.stationName(stationId),
                style: context.text.titleLarge?.copyWith(
                  color: context.colors.onPrimary,
                ),
              ),
            ),
            Text(
              Fmt.time(DateTime.now()),
              style: context.text.titleLarge?.copyWith(
                color: context.colors.onPrimary,
              ),
            ),
            Icon(Icons.expand_more_rounded, color: context.colors.onPrimary),
          ],
        ),
      ),
    ),
  );
}
