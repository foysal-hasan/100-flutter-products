import 'package:starchart/core/core.dart';

import '../../domain/constellation.dart';
import '../../domain/deep_sky.dart';
import '../../domain/planet.dart';
import '../../domain/sky.dart';
import '../../domain/target.dart';
import '../sky_context.dart';
import '../widgets/constellation_section.dart';
import '../widgets/fact_table.dart';
import '../widgets/night_chart.dart';
import '../widgets/observation_tile.dart';
import '../widgets/planet_globe.dart';
import '../widgets/planet_section.dart';
import '../widgets/target_art.dart';
import '../widgets/target_tile.dart';
import 'moon_page.dart';
import 'observation_form_page.dart';

/// Detail page of any sky object.
class TargetPage extends StatelessWidget {
  const TargetPage({super.key, required this.targetId});

  final String targetId;

  @override
  Widget build(BuildContext context) {
    final sky = context.watchSky();
    final target = sky.target(targetId);
    if (target == null) return Scaffold(appBar: AppBar());
    final planned = sky.isPlanned(targetId);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: planned ? 'Remove from plan' : 'Add to plan',
            onPressed: () => context.togglePlan(targetId),
            icon: Icon(
              planned
                  ? Icons.bookmark_added_rounded
                  : Icons.bookmark_add_outlined,
              color: planned ? context.glow : null,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            context.push<void>(ObservationFormPage(targetId: targetId)),
        icon: const Icon(Icons.visibility_outlined),
        label: const Text('Log sighting'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          Center(
            child: switch (target) {
              final Planet p => PlanetGlobe(planet: p, size: 210),
              Constellation _ => const SizedBox.shrink(),
              _ => TargetArt(target: target, size: 170),
            },
          ),
          const SizedBox(height: 14),
          Text(
            target.title,
            textAlign: TextAlign.center,
            style: context.text.displaySmall,
          ),
          Text(
            target.subtitle,
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (target is Constellation) ...[
            const SizedBox(height: 16),
            ConstellationChart(constellation: target),
          ],
          SectionHeader('Tonight from ${sky.site.name}'),
          _Tonight(sky: sky, target: target),
          switch (target) {
            final Planet p => PlanetSection(planet: p),
            final Constellation c => ConstellationSection(constellation: c),
            final DeepSkyObject d => _DeepSkyDetails(object: d),
            final Star s => _StarDetails(star: s, sky: sky),
            _ => Padding(
              padding: const EdgeInsets.only(top: 16),
              child: OutlinedButton(
                onPressed: () => context.push<void>(const MoonPage()),
                child: const Text('Phases and calendar'),
              ),
            ),
          },
          _History(sky: sky, targetId: targetId),
        ],
      ),
    );
  }
}

class _Tonight extends StatelessWidget {
  const _Tonight({required this.sky, required this.target});

  final Sky sky;
  final SkyTarget target;

  @override
  Widget build(BuildContext context) {
    final passage = sky.night.passage(target);
    final site = sky.site;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NightChart(night: sky.night, target: target),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final (label, value) in [
              (
                'Rises',
                passage.isAlwaysUp ? 'Always up' : site.clock(passage.rise),
              ),
              ('Best', passage.isVisible ? site.clock(passage.best) : '--'),
              ('Sets', passage.isAlwaysUp ? 'Never' : site.clock(passage.set)),
            ])
              Expanded(
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(value, style: context.text.titleLarge),
                    ),
                    Text(
                      label,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          passageLabel(site, target, passage),
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(
            color: passage.isVisible ? context.glow : null,
          ),
        ),
      ],
    );
  }
}

class _DeepSkyDetails extends StatelessWidget {
  const _DeepSkyDetails({required this.object});

  final DeepSkyObject object;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionHeader('What you see'),
      Text(object.description, style: context.text.bodyLarge),
      const SizedBox(height: 16),
      FactTable([
        ('Type', object.type.label),
        ('Constellation', object.constellation),
        ('Distance', object.distance),
        ('Magnitude', object.magnitude.toStringAsFixed(1)),
        ('Use at least', object.instrument.label),
      ]),
    ],
  );
}

class _StarDetails extends StatelessWidget {
  const _StarDetails({required this.star, required this.sky});

  final Star star;
  final Sky sky;

  @override
  Widget build(BuildContext context) {
    final distance = star.lightYears;
    final home = sky.constellations
        .where((c) => c.name == star.constellation)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('About this star'),
        FactTable([
          ('Colour', star.color.label),
          ('Magnitude', star.magnitude.toStringAsFixed(2)),
          (
            'Distance',
            distance == null
                ? 'Not well known'
                : '${distance == distance.roundToDouble() ? distance.round() : distance} light years',
          ),
          if (distance != null)
            (
              'Light left it in',
              'about ${DateTime.now().year - distance.round()}',
            ),
        ]),
        if (home != null) ...[
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () =>
                context.push<void>(TargetPage(targetId: home.targetId)),
            child: Text('See ${home.name}'),
          ),
        ],
      ],
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.sky, required this.targetId});

  final Sky sky;
  final String targetId;

  @override
  Widget build(BuildContext context) {
    final mine = sky.observations.where((o) => o.targetId == targetId).toList();
    if (mine.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          mine.length == 1
              ? 'You saw it once'
              : 'You saw it ${mine.length} times',
        ),
        for (final o in mine) ObservationTile(observation: o, sky: sky),
      ],
    );
  }
}
