import 'package:trailmark/core/core.dart';

import '../../domain/community.dart';
import '../../domain/hike.dart';
import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/walk_cubit.dart';
import '../widgets/community_sections.dart';
import '../widgets/elevation_chart.dart';
import '../widgets/landscape.dart';
import '../widgets/log_hike_sheet.dart';
import '../widgets/trail_card.dart';
import 'plan_form_page.dart';
import 'trail_map_page.dart';
import 'walk_page.dart';

class TrailPage extends StatelessWidget {
  const TrailPage({super.key, required this.trailId});

  final String trailId;

  Future<void> _start(BuildContext context, Trail trail) async {
    final walk = context.read<WalkCubit>();
    if (walk.state.isActive && walk.state.trail!.id != trail.id) {
      return context.toast('Finish ${walk.state.trail!.name} first');
    }
    final report = currentCondition(
      context.read<CollectionCubit<ConditionReport>>().items,
      trail.id,
      DateTime.now(),
    );
    if (report?.status == TrailStatus.closed) {
      final confirmed = await context.confirm(
        title: 'This trail is reported closed',
        message: report!.note,
        action: 'Start anyway',
      );
      if (!confirmed || !context.mounted) return;
    }
    walk.start(trail, context.read<SettingsCubit>().state.pace);
    await context.push<void>(const WalkPage());
  }

  @override
  Widget build(BuildContext context) {
    final trail = context.watch<CollectionCubit<Trail>>().byId(trailId);
    if (trail == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.terrain, title: 'Trail not found'),
      );
    }
    final settings = context.watch<SettingsCubit>().state;
    final hikes = context.watch<CollectionCubit<Hike>>().items;
    final best = HikeStats(hikes, DateTime.now()).bestMinutes(trail.id);
    final times = hikes.where((h) => h.trailId == trail.id).length;
    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      context.push<void>(PlanFormPage(trailId: trail.id)),
                  child: const Text('Plan'),
                ),
              ),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () => _start(context, trail),
                  icon: const Icon(Icons.navigation_rounded, size: 20),
                  label: const Text('Start hike'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 230,
            pinned: true,
            backgroundColor: context.colors.surface,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton(
                tooltip: 'Back',
                style: IconButton.styleFrom(
                  backgroundColor: context.colors.surfaceContainerLowest,
                ),
                onPressed: () => context.pop<void>(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            actions: [
              SaveButton(trail, onArtwork: true),
              const SizedBox(width: 10),
            ],
            flexibleSpace: FlexibleSpaceBar(background: Landscape(trail)),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            sliver: SliverList.list(
              children: [
                Text(trail.name, style: context.text.headlineLarge),
                const SizedBox(height: 4),
                Text(
                  '${trail.region}, ${trail.shape.label.toLowerCase()}',
                  style: context.text.titleMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Gap.md),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Pill(
                      trail.difficulty.label,
                      color: difficultyColor(trail.difficulty),
                    ),
                    for (final f in trail.features) Pill(f.label, icon: f.icon),
                  ],
                ),
                const SizedBox(height: Gap.lg),
                Text(trail.about, style: context.text.bodyLarge),
                const SizedBox(height: Gap.lg),
                Row(
                  spacing: Gap.sm,
                  children: [
                    for (final (label, value) in [
                      ('Distance', settings.distance(trail.km)),
                      ('Climb', settings.height(trail.gain)),
                      (
                        'Your time',
                        hours(trail.estimate(settings.pace).inMinutes),
                      ),
                    ])
                      Expanded(
                        child: StatTile(label: label, value: value),
                      ),
                  ],
                ),
                SectionHeader(
                  'Elevation and map',
                  actionLabel: 'Open map',
                  onAction: () =>
                      context.push<void>(TrailMapPage(trail: trail)),
                ),
                AppCard(
                  onTap: () => context.push<void>(TrailMapPage(trail: trail)),
                  child: Column(
                    children: [
                      ElevationChart(trail: trail),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(settings.height(trail.elevation.first)),
                          Text(
                            'Highest ${settings.height(trail.summit)}',
                            style: context.text.titleSmall,
                          ),
                          Text(settings.distance(trail.km)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SectionHeader('Before you go'),
                _Facts(trail: trail, times: times, best: best),
                ConditionSection(trail: trail),
                ReviewSection(trail: trail),
                const SizedBox(height: Gap.lg),
                OutlinedButton(
                  onPressed: () =>
                      context.sheet<void>((_) => LogHikeSheet(trail: trail)),
                  child: const Text('Log a past hike'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.trail, required this.times, required this.best});

  final Trail trail;
  final int times;
  final int? best;

  static String _month(int m) => Fmt.pattern('MMM', DateTime(2026, m));

  @override
  Widget build(BuildContext context) {
    final open = trail.inSeason(DateTime.now().month);
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          for (final (i, (icon, text, color)) in [
            (Icons.local_parking_rounded, trail.trailhead, null),
            (
              Icons.calendar_month_rounded,
              trail.firstMonth == 1 && trail.lastMonth == 12
                  ? 'Good all year'
                  : 'Best ${_month(trail.firstMonth)} to '
                        '${_month(trail.lastMonth)}'
                        '${open ? '' : ', out of season now'}',
              open ? null : const Color(0xFFD97706),
            ),
            (
              Icons.flag_rounded,
              times == 0
                  ? 'You have not hiked this yet'
                  : 'Hiked $times time${times == 1 ? '' : 's'}'
                        '${best == null ? '' : ', best ${hours(best!)}'}',
              null,
            ),
          ].indexed) ...[
            if (i > 0) const Divider(indent: 36),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                spacing: 14,
                children: [
                  Icon(icon, size: 22, color: color ?? context.colors.primary),
                  Expanded(
                    child: Text(
                      text,
                      style: context.text.bodyLarge?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
