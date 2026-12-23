import 'package:hydrate/core/core.dart';

import '../../domain/rhythm.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/water_vessel.dart';

class AwardsPage extends StatelessWidget {
  const AwardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final all = awards(context.watchBook())
      ..sort((a, b) => b.progress.compareTo(a.progress));
    return Scaffold(
      appBar: AppBar(title: const Text('Awards')),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisExtent: 216,
          mainAxisSpacing: Gap.md,
          crossAxisSpacing: Gap.md,
        ),
        itemCount: all.length,
        itemBuilder: (context, index) => _AwardCard(all[index]),
      ),
    );
  }
}

class _AwardCard extends StatelessWidget {
  const _AwardCard(this.award);

  final Award award;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    child: Column(
      children: [
        WaterVessel(
          size: 84,
          level: award.progress,
          child: Icon(
            award.earned
                ? Icons.emoji_events_rounded
                : Icons.lock_outline_rounded,
            size: 30,
            color: award.earned
                ? context.colors.tertiary
                : context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.md),
        Text(
          award.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall,
        ),
        const SizedBox(height: 2),
        Expanded(
          child: Text(
            award.detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          award.earned ? 'Earned' : '${award.current} of ${award.target}',
          style: context.text.labelMedium?.copyWith(
            color: award.earned
                ? context.colors.tertiary
                : context.colors.primary,
          ),
        ),
      ],
    ),
  );
}
