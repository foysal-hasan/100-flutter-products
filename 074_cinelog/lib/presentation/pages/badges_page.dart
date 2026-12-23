import 'package:cinelog/core/core.dart';

import '../../domain/badges.dart';
import '../../domain/film.dart';
import '../film_context.dart';

class BadgesPage extends StatelessWidget {
  const BadgesPage({super.key});

  static const _icons = {
    'Regular': Icons.event_seat_rounded,
    'Genre hopper': Icons.shuffle_rounded,
    'Double feature': Icons.looks_two_rounded,
    'Completionist': Icons.done_all_rounded,
    'Old friend': Icons.replay_rounded,
    'Big screen': Icons.theaters_rounded,
    'Critic': Icons.rate_review_rounded,
    'Marathon': Icons.timer_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final badges = computeBadges(
      context.diary,
      context.all<Film>(),
      now: DateTime.now(),
    )..sort((a, b) => b.progress.compareTo(a.progress));
    return Scaffold(
      appBar: AppBar(title: const Text('Badges')),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 220,
          mainAxisExtent: 196,
          mainAxisSpacing: Gap.md,
          crossAxisSpacing: Gap.md,
        ),
        itemCount: badges.length,
        itemBuilder: (context, i) {
          final badge = badges[i];
          final tone = badge.isEarned
              ? context.colors.tertiary
              : context.colors.onSurfaceVariant;
          return AppCard(
            child: Column(
              children: [
                ProgressRing(
                  value: badge.progress,
                  size: 66,
                  thickness: 5,
                  color: tone,
                  child: Icon(_icons[badge.name], color: tone, size: 28),
                ),
                const SizedBox(height: Gap.md),
                Text(badge.name, style: context.text.titleSmall),
                const SizedBox(height: 2),
                Text(
                  badge.rule,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Text(
                  badge.isEarned
                      ? 'Earned'
                      : '${badge.current} of ${badge.target}',
                  style: context.text.labelMedium?.copyWith(color: tone),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
