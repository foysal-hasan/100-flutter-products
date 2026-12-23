import 'package:starchart/core/core.dart';

import '../../domain/deep_sky.dart';
import '../../domain/moon_phase.dart';
import '../../domain/night.dart';
import '../../domain/planet.dart';
import '../../domain/sky.dart';
import '../cubits/settings_cubit.dart';
import '../sky_context.dart';
import '../widgets/event_tile.dart';
import '../widgets/moon_disc.dart';
import '../widgets/night_chart.dart';
import '../widgets/target_tile.dart';
import 'moon_page.dart';
import 'plan_page.dart';
import 'sites_page.dart';
import 'sky_settings_page.dart';

class TonightPage extends StatelessWidget {
  const TonightPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sky = context.watchSky();
    final settings = context.settings;
    final picks = _picks(sky);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: TextButton.icon(
          onPressed: () => context.push<void>(const SitesPage()),
          icon: const Icon(Icons.place_outlined, size: 20),
          label: Text(
            sky.site.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          IconButton(
            tooltip: settings.isRedLight ? 'Turn off red light' : 'Red light',
            onPressed: () => context.read<SkySettingsCubit>().save(
              settings.copyWith(isRedLight: !settings.isRedLight),
            ),
            icon: Icon(
              settings.isRedLight
                  ? Icons.flashlight_off_outlined
                  : Icons.flashlight_on_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const SkySettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: CollectionView<Planet>(
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            _NightHeader(sky: sky),
            const SizedBox(height: 12),
            _MoonCard(sky: sky),
            const SizedBox(height: 12),
            _PlanCard(sky: sky),
            const SectionHeader('Planets tonight'),
            if (sky.visiblePlanets.isEmpty)
              Text(
                'No bright planet is well placed tonight.',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            for (final (planet, passage) in sky.visiblePlanets)
              TargetTile(
                target: planet,
                site: sky.site,
                passage: passage,
                isSeen: sky.isSeen(planet.targetId),
              ),
            if (picks.isNotEmpty) ...[
              const SectionHeader(
                'Worth finding',
                padding: EdgeInsets.only(top: 14, bottom: 12),
              ),
              for (final (object, passage) in picks)
                TargetTile(
                  target: object,
                  site: sky.site,
                  passage: passage,
                  isSeen: sky.isSeen(object.targetId),
                ),
            ],
            SectionHeader(
              'Coming up',
              actionLabel: 'All events',
              onAction: () => AppShell.goTo(context, 3),
              padding: const EdgeInsets.only(top: 14, bottom: 12),
            ),
            for (final e in sky.events(days: 60).take(3))
              EventTile(event: e, site: sky.site),
          ],
        ),
      ),
    );
  }

  /// Best placed deep-sky objects, unseen ones first.
  static List<(DeepSkyObject, Passage)> _picks(Sky sky) {
    final list = [
      for (final d in sky.deepSky)
        if (d.magnitude <= sky.site.limitingMagnitude + 3)
          if (sky.night.passage(d) case final p when p.bestAltitude > 35)
            (d, p),
    ]..sort((a, b) => a.$1.magnitude.compareTo(b.$1.magnitude));
    final fresh = list.where((e) => !sky.isSeen(e.$1.targetId));
    return [
      ...fresh,
      ...list.where((e) => sky.isSeen(e.$1.targetId)),
    ].take(3).toList();
  }
}

class _NightHeader extends StatelessWidget {
  const _NightHeader({required this.sky});

  final Sky sky;

  @override
  Widget build(BuildContext context) {
    final night = sky.night;
    final site = sky.site;
    final dark = night.darkness;
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          night.darkStart == null
              ? 'No true darkness'
              : 'Dark from ${site.clock(night.darkStart)}',
          style: context.text.headlineLarge,
        ),
        const SizedBox(height: 2),
        Text(
          night.darkStart == null
              ? 'The Sun stays close to the horizon tonight.'
              : 'until ${site.clock(night.darkEnd)}, ${dark.inHours} h ${dark.inMinutes % 60} min to observe',
          style: muted,
        ),
        const SizedBox(height: 16),
        NightChart(night: night, height: 88),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: Text('Sunset ${site.clock(night.sunset)}')),
            Text('Sunrise ${site.clock(night.sunrise)}'),
          ],
        ),
      ],
    );
  }
}

class _MoonCard extends StatelessWidget {
  const _MoonCard({required this.sky});

  final Sky sky;

  @override
  Widget build(BuildContext context) {
    final phase = MoonPhase(sky.night.showTime(sky.now));
    final passage = sky.night.passage(Sky.moon);
    final lit = phase.illumination;
    return AppCard(
      onTap: () => context.push<void>(const MoonPage()),
      child: Row(
        children: [
          MoonDisc(phase: phase, size: 58),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(phase.name, style: context.text.titleMedium),
                Text(
                  '${Fmt.percent(lit)} lit, rises ${sky.site.clock(passage.rise)}, sets ${sky.site.clock(passage.set)}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  lit > 0.6
                      ? 'Bright sky: go for the Moon and planets'
                      : lit > 0.25
                      ? 'Fair for star clusters'
                      : 'Dark sky: a night for galaxies',
                  style: context.text.bodySmall?.copyWith(color: context.glow),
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

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.sky});

  final Sky sky;

  @override
  Widget build(BuildContext context) {
    final visible = sky.orderedPlan.where((e) => e.$2.isVisible).toList();
    final first = visible.firstOrNull;
    return AppCard(
      onTap: () => context.push<void>(const PlanPage()),
      child: Row(
        children: [
          Icon(Icons.checklist_rtl_rounded, color: context.colors.primary),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Your plan', style: context.text.titleMedium),
                Text(
                  sky.plan.isEmpty
                      ? 'Pick objects and get them in viewing order'
                      : first == null
                      ? 'None of your ${sky.plan.length} objects is up tonight'
                      : '${visible.length} of ${sky.plan.length} up tonight, start with ${first.$1.title} at ${sky.site.clock(first.$2.best)}',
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
