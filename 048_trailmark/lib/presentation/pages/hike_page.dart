import 'package:trailmark/core/core.dart';

import '../../domain/community.dart';
import '../../domain/hike.dart';
import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';
import '../widgets/log_hike_sheet.dart';
import '../widgets/review_sheet.dart';
import '../widgets/topo_map.dart';
import '../widgets/trail_card.dart';

/// One logged hike, also shown as the summary after a walk.
class HikePage extends StatelessWidget {
  const HikePage({super.key, required this.hikeId, this.celebrate = false});

  final String hikeId;
  final bool celebrate;

  void _delete(BuildContext context, Hike hike) {
    final cubit = context.read<CollectionCubit<Hike>>()..remove(hike.id);
    showUndo(context, 'Hike deleted', () => cubit.add(hike));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final log = context.watch<CollectionCubit<Hike>>();
    final hike = log.byId(hikeId);
    if (hike == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.hiking_rounded,
          title: 'Hike not found',
        ),
      );
    }
    final settings = context.watch<SettingsCubit>().state;
    final trail = context.watch<CollectionCubit<Trail>>().byId(hike.trailId);
    final stats = HikeStats(log.items, DateTime.now());
    final earlier = HikeStats(
      log.items.where((h) => h.id != hike.id).toList(),
      DateTime.now(),
    );
    final trophies = celebrate
        ? Trophy.values.where((t) => t.earned(stats) && !t.earned(earlier))
        : const <Trophy>[];
    final best = earlier.bestMinutes(hike.trailId);
    final reviewable =
        reviewBlocker(
          hike.trailId,
          context.watch<CollectionCubit<Review>>().items,
          [hike.trailId],
        ) ==
        null;
    return Scaffold(
      appBar: AppBar(
        title: Text(celebrate ? 'Hike complete' : 'Hike'),
        actions: [
          IconButton(
            tooltip: 'Edit hike',
            onPressed: () =>
                context.sheet<void>((_) => LogHikeSheet(existing: hike)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete hike',
            onPressed: () => _delete(context, hike),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          if (trail != null)
            SizedBox(
              height: 200,
              child: TopoMap(
                trail: trail,
                km: hike.finished ? null : hike.km,
                radius: 22,
              ),
            ),
          const SizedBox(height: Gap.lg),
          Text(hike.trailName, style: context.text.headlineMedium),
          Text(
            '${Fmt.pattern('EEEE, d MMMM y', hike.date)}'
            '${hike.finished ? '' : ', cut short'}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          for (final t in trophies)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: AppCard(
                color: context.colors.tertiary.withValues(alpha: 0.12),
                child: RowTile(
                  padding: EdgeInsets.zero,
                  leading: IconBadge(t.icon, color: context.colors.tertiary),
                  title: 'New trophy: ${t.title}',
                  subtitle: t.goal,
                ),
              ),
            ),
          const SizedBox(height: Gap.lg),
          AppCard(
            child: Column(
              children: [
                InfoRow('Distance', settings.distance(hike.km), strong: true),
                InfoRow('Time', hours(hike.minutes), strong: true),
                const Divider(height: 20),
                InfoRow('Climb', settings.height(hike.gain)),
                InfoRow('Highest point', settings.height(hike.summit)),
                InfoRow('Speed', '${settings.distance(hike.speed)} per hour'),
                InfoRow('Effort', effortLabels[hike.effort - 1]),
                if (best != null && hike.finished)
                  InfoRow(
                    'Against your best',
                    hike.minutes <= best
                        ? '${hours(best - hike.minutes)} faster'
                        : '${hours(hike.minutes - best)} slower',
                    color: hike.minutes <= best
                        ? const Color(0xFF16A34A)
                        : null,
                  ),
              ],
            ),
          ),
          if (hike.note.isNotEmpty) ...[
            const SizedBox(height: Gap.md),
            AppCard(child: Text(hike.note, style: context.text.bodyLarge)),
          ],
          if (trail != null) ...[
            const SectionHeader('Trail'),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: TrailRow(
                trail,
                trailing: const Icon(Icons.chevron_right_rounded),
              ),
            ),
          ],
          if (reviewable) ...[
            const SizedBox(height: Gap.lg),
            FilledButton(
              onPressed: () => context.sheet<void>(
                (_) => ReviewSheet(trailId: hike.trailId),
              ),
              child: const Text('Review this trail'),
            ),
          ],
        ],
      ),
    );
  }
}
