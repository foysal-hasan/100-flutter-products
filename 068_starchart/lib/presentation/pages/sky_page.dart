import 'package:starchart/core/core.dart';

import '../../domain/astronomy.dart';
import '../../domain/constellation.dart';
import '../../domain/site.dart';
import '../../domain/sky.dart';
import '../../domain/target.dart';
import '../sky_context.dart';
import '../widgets/layers_sheet.dart';
import '../widgets/sky_map.dart';
import '../widgets/target_art.dart';
import 'target_page.dart';

class SkyPage extends StatefulWidget {
  const SkyPage({super.key});

  @override
  State<SkyPage> createState() => _SkyPageState();
}

class _SkyPageState extends State<SkyPage> {
  final _zoom = TransformationController();

  /// Minutes from the start of the slider; null follows the best time tonight.
  double? _minutes;
  SkyTarget? _selected;

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _openLayers() => context.sheet<void>((_) => const LayersSheet());

  @override
  Widget build(BuildContext context) {
    final sky = context.watchSky();
    final settings = context.settings;
    final night = sky.night;
    final minutes =
        _minutes ??
        night
            .showTime(sky.now)
            .difference(night.start)
            .inMinutes
            .clamp(0, 1440)
            .toDouble();
    final time = night.start.add(Duration(minutes: minutes.round()));
    final overhead = sky.overhead(time).take(3).map((e) => e.$1.name);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sky map'),
        actions: [
          IconButton(
            tooltip: 'Reset zoom',
            onPressed: () => _zoom.value = Matrix4.identity(),
            icon: const Icon(Icons.center_focus_strong_outlined),
          ),
          IconButton(
            tooltip: 'Layers',
            onPressed: _openLayers,
            icon: const Icon(Icons.layers_outlined),
          ),
        ],
      ),
      body: CollectionView<Constellation>(
        builder: (context, _) => LayoutBuilder(
          builder: (context, box) => Column(
            children: [
              if (box.maxHeight > 600)
                _BrightNow(
                  sky: sky,
                  time: time,
                  selected: _selected?.targetId,
                  onSelect: (t) => setState(() => _selected = t),
                ),
              Expanded(
                child: ClipRect(
                  child: InteractiveViewer(
                    transformationController: _zoom,
                    maxScale: 5,
                    child: SkyMap(
                      sky: sky,
                      time: time,
                      showLines: settings.showLines,
                      showNames: settings.showNames,
                      selected: _selected?.targetId,
                      onSelect: (t) => setState(() => _selected = t),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  children: [
                    SizedBox(
                      height: 74,
                      child: _selected == null
                          ? Center(
                              child: Text(
                                overhead.isEmpty
                                    ? 'Tap a star or planet to identify it.'
                                    : 'Highest now: ${overhead.join(', ')}. Tap a star or planet to identify it.',
                                textAlign: TextAlign.center,
                                style: context.text.bodyMedium?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            )
                          : _Selection(
                              target: _selected!,
                              site: sky.site,
                              time: time,
                            ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        SizedBox(
                          width: 58,
                          child: Text(
                            sky.site.clock(time),
                            style: context.text.titleLarge,
                          ),
                        ),
                        Expanded(
                          child: Slider(
                            value: minutes,
                            max: 1440,
                            divisions: 144,
                            onChanged: (v) => setState(() => _minutes = v),
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(
                            () => _minutes = sky.now
                                .toUtc()
                                .difference(night.start)
                                .inMinutes
                                .clamp(0, 1440)
                                .toDouble(),
                          ),
                          child: const Text('Now'),
                        ),
                      ],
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
}

/// Brightest objects above the horizon as shortcuts into the map.
class _BrightNow extends StatelessWidget {
  const _BrightNow({
    required this.sky,
    required this.time,
    required this.selected,
    required this.onSelect,
  });

  final Sky sky;
  final DateTime time;
  final String? selected;
  final ValueChanged<SkyTarget> onSelect;

  @override
  Widget build(BuildContext context) {
    final up = [
      for (final t in sky.targets)
        if (t.kind != TargetKind.constellation &&
            t.kind != TargetKind.deepSky &&
            t.magnitudeAt(time) < 2 &&
            sky.site.look(t.positionAt(time), time).altitude > 5)
          t,
    ]..sort((a, b) => a.magnitudeAt(time).compareTo(b.magnitudeAt(time)));
    return SizedBox(
      height: 92,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          for (final t in up.take(12))
            InkWell(
              onTap: () => onSelect(t),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 82,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: t.targetId == selected
                        ? context.glow
                        : Colors.transparent,
                  ),
                ),
                child: Column(
                  children: [
                    TargetArt(target: t, size: 44),
                    const SizedBox(height: 6),
                    Text(
                      t.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Selection extends StatelessWidget {
  const _Selection({
    required this.target,
    required this.site,
    required this.time,
  });

  final SkyTarget target;
  final Site site;
  final DateTime time;

  @override
  Widget build(BuildContext context) {
    final Horizontal place = site.look(target.positionAt(time), time);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      onTap: () => context.push<void>(TargetPage(targetId: target.targetId)),
      child: Row(
        children: [
          TargetArt(target: target, size: 46),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  target.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  place.altitude < 0
                      ? 'Below the horizon at this time'
                      : '${place.altitude.round()} degrees up, ${compassName(place.azimuth)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
