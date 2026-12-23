import 'package:starchart/core/core.dart';

import '../../domain/constellation.dart';
import '../pages/target_page.dart';
import '../sky_context.dart';
import 'sky_canvas.dart';
import 'target_art.dart';

/// Interactive chart: tap a star to name it, or hide the lines and test
/// yourself.
class ConstellationChart extends StatefulWidget {
  const ConstellationChart({super.key, required this.constellation});

  final Constellation constellation;

  @override
  State<ConstellationChart> createState() => _ConstellationChartState();
}

class _ConstellationChartState extends State<ConstellationChart> {
  bool _showLines = true;
  Star? _selected;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AspectRatio(
          aspectRatio: 1.15,
          child: SkyCanvas(
            constellation: widget.constellation,
            showLines: _showLines,
            selected: _selected,
            onStarTap: (s) => setState(() => _selected = s),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: Text(
              _selected == null
                  ? 'Tap a star to name it'
                  : '${_selected!.name}, magnitude ${_selected!.magnitude}',
              style: context.text.titleSmall,
            ),
          ),
          Text('Lines', style: context.text.bodyMedium),
          const SizedBox(width: 8),
          Switch(
            value: _showLines,
            onChanged: (v) => setState(() => _showLines = v),
          ),
        ],
      ),
    ],
  );
}

class ConstellationSection extends StatelessWidget {
  const ConstellationSection({super.key, required this.constellation});

  final Constellation constellation;

  @override
  Widget build(BuildContext context) {
    final sky = context.watchSky();
    final stars = constellation.stars.toList()
      ..sort((a, b) => a.magnitude.compareTo(b.magnitude));
    final nearby = sky.deepSky
        .where((d) => d.constellation == constellation.name)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('How to find it'),
        Text(constellation.tip, style: context.text.bodyLarge),
        const SizedBox(height: 6),
        Text(
          'High in the evening during northern ${constellation.season.toLowerCase()}.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SectionHeader('The story'),
        Text(constellation.story, style: context.text.bodyLarge),
        if (nearby.isNotEmpty) ...[
          const SectionHeader('Inside its borders'),
          for (final d in nearby)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: TargetArt(target: d, size: 44),
              title: Text(d.name),
              subtitle: Text(d.subtitle),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(TargetPage(targetId: d.targetId)),
            ),
        ],
        const SectionHeader('Brightest stars'),
        for (final s in stars.take(5))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: TargetArt(target: s, size: 40),
            title: Text(s.name),
            subtitle: Text(s.color.label),
            trailing: Text(
              s.magnitude.toStringAsFixed(1),
              style: context.text.titleSmall,
            ),
            onTap: () => context.push<void>(TargetPage(targetId: s.targetId)),
          ),
      ],
    );
  }
}
