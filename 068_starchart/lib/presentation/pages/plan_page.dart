import 'package:starchart/core/core.dart';

import '../../domain/observation.dart';
import '../sky_context.dart';
import '../widgets/target_tile.dart';
import 'observation_form_page.dart';

/// Chosen objects in the order they are best seen tonight.
class PlanPage extends StatelessWidget {
  const PlanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sky = context.watchSky();
    final plan = sky.orderedPlan;
    final visible = plan.where((e) => e.$2.isVisible).toList();
    final hidden = plan.where((e) => !e.$2.isVisible).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Observing plan')),
      body: CollectionView<PlanItem>(
        empty: EmptyState(
          icon: Icons.checklist_rtl_rounded,
          title: 'Plan your night',
          message:
              'Open any object and tap the bookmark. Your picks are sorted by the best time to see them.',
          actionLabel: 'Browse objects',
          onAction: () => context.pop(),
        ),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            Text(
              '${visible.length} up tonight from ${sky.site.name}',
              style: context.text.titleMedium,
            ),
            const SizedBox(height: 14),
            for (final (target, passage) in visible) ...[
              Text(
                sky.site.clock(passage.best),
                style: context.text.labelLarge?.copyWith(color: context.glow),
              ),
              const SizedBox(height: 6),
              Dismissible(
                key: ValueKey(target.targetId),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => context.togglePlan(target.targetId),
                child: TargetTile(
                  target: target,
                  site: sky.site,
                  passage: passage,
                  trailing: IconButton(
                    tooltip: 'Log ${target.title}',
                    onPressed: () => context.push<void>(
                      ObservationFormPage(targetId: target.targetId),
                    ),
                    icon: Icon(
                      Icons.check_circle_outline_rounded,
                      color: context.colors.primary,
                    ),
                  ),
                ),
              ),
            ],
            if (hidden.isNotEmpty) ...[
              const SectionHeader('Not up tonight'),
              for (final (target, passage) in hidden)
                TargetTile(
                  target: target,
                  site: sky.site,
                  passage: passage,
                  trailing: IconButton(
                    tooltip: 'Remove ${target.title}',
                    onPressed: () => context.togglePlan(target.targetId),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
