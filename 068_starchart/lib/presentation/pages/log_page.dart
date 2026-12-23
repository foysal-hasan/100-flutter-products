import 'package:starchart/core/core.dart';

import '../../domain/observation.dart';
import '../../domain/sky.dart';
import '../../domain/target.dart';
import '../sky_context.dart';
import '../widgets/observation_tile.dart';

class LogPage extends StatefulWidget {
  const LogPage({super.key});

  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  final _query = TextEditingController();
  TargetKind? _kind;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _query.clear();
    _kind = null;
  });

  @override
  Widget build(BuildContext context) {
    final sky = context.watchSky();
    final query = _query.text.trim().toLowerCase();
    final shown = sky.observations.where((o) {
      final target = sky.target(o.targetId);
      return (_kind == null || target?.kind == _kind) &&
          '${target?.title} ${o.notes} ${o.siteName}'.toLowerCase().contains(
            query,
          );
    }).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Your log')),
      body: CollectionView<Observation>(
        empty: EmptyState(
          icon: Icons.visibility_outlined,
          title: 'No sightings yet',
          message: 'Start with the Moon. Open any object and tap Log sighting.',
          actionLabel: 'Find something',
          onAction: () => AppShell.goTo(context, 2),
        ),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            _Collection(sky: sky),
            const SizedBox(height: 16),
            SearchField(
              controller: _query,
              hint: 'Search objects, places and notes',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            ChoiceChips<TargetKind?>(
              values: const [null, ...TargetKind.values],
              selected: _kind,
              labelOf: (k) => k?.label ?? 'All',
              onSelected: (k) => setState(() => _kind = k),
            ),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No matching sightings',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final (i, o) in shown.indexed) ...[
              if (i == 0 || shown[i - 1].at.month != o.at.month)
                SectionHeader(
                  Fmt.pattern('MMMM y', o.at),
                  padding: EdgeInsets.only(top: i == 0 ? 18 : 14, bottom: 10),
                ),
              ObservationTile(observation: o, sky: sky),
            ],
          ],
        ),
      ),
    );
  }
}

/// How much of each catalogue has been seen.
class _Collection extends StatelessWidget {
  const _Collection({required this.sky});

  final Sky sky;

  @override
  Widget build(BuildContext context) {
    final nights = {for (final o in sky.observations) o.at.dateOnly}.length;
    (int, int) count(TargetKind kind) {
      final all = sky.targets.where((t) => t.kind == kind);
      return (all.where((t) => sky.isSeen(t.targetId)).length, all.length);
    }

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${sky.observations.length} sightings',
            style: context.text.headlineMedium,
          ),
          Text(
            'over $nights ${nights == 1 ? 'night' : 'nights'} under the stars',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (label, (seen, total)) in [
                ('Planets', count(TargetKind.planet)),
                ('Figures', count(TargetKind.constellation)),
                ('Deep sky', count(TargetKind.deepSky)),
              ])
                Expanded(
                  child: Column(
                    children: [
                      ProgressRing(
                        value: total == 0 ? 0 : seen / total,
                        size: 68,
                        thickness: 7,
                        color: context.glow,
                        child: Text(
                          '$seen/$total',
                          style: context.text.labelLarge,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(label, style: context.text.bodySmall),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
