import 'package:pulsefit/core/core.dart';

import '../../domain/plan.dart';
import '../../domain/workout.dart';
import '../pages/program_page.dart';
import '../pages/workout_detail_page.dart';
import 'body_map.dart';

/// Lead card of the Train tab: today's session, a finished one, or rest.
class TodayHero extends StatelessWidget {
  const TodayHero({super.key, required this.week});

  final List<PlannedDay> week;

  @override
  Widget build(BuildContext context) {
    final programs = context.watch<CollectionCubit<Program>>();
    final today = week.firstWhere((d) => d.date.isSameDay(DateTime.now()));
    final next = week
        .where((d) => d.status == DayStatus.upcoming)
        .map((d) => programs.byId(d.plan!.programId))
        .nonNulls
        .firstOrNull;
    final planned = today.plan == null
        ? null
        : programs.byId(today.plan!.programId);
    if (today.log != null) {
      final log = today.log!;
      return _HeroCard(
        color: const Color(0xFF1F8A5B),
        eyebrow: 'DONE FOR TODAY',
        title: log.title,
        detail: next == null
            ? '${log.minutes} min logged. Recover well.'
            : '${log.minutes} min logged. Next up: ${next.title}.',
        muscles: const {},
        action: 'See workout',
        icon: Icons.check_rounded,
        onTap: () => context.push<void>(WorkoutDetailPage(logId: log.id)),
      );
    }
    if (planned != null && today.status == DayStatus.today) {
      return _HeroCard(
        color: Color(planned.color),
        eyebrow: 'TODAY',
        title: planned.title,
        detail:
            '${planned.exercises.length} exercises · ${planned.estimatedMinutes} min · ${planned.level}',
        muscles: {for (final e in planned.exercises) e.muscle: 1},
        action: 'View workout',
        icon: Icons.play_arrow_rounded,
        onTap: () => context.push<void>(ProgramPage(programId: planned.id)),
      );
    }
    final fallback = next ?? programs.items.first;
    return _HeroCard(
      color: const Color(0xFF3B5BA9),
      eyebrow: today.status == DayStatus.skipped ? 'SKIPPED TODAY' : 'REST DAY',
      title: 'Let it sink in',
      detail: 'Muscle grows between sessions. Next up: ${fallback.title}.',
      muscles: {for (final e in fallback.exercises) e.muscle: 0.6},
      action: 'View workout',
      icon: Icons.bolt_rounded,
      onTap: () => context.push<void>(ProgramPage(programId: fallback.id)),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.color,
    required this.eyebrow,
    required this.title,
    required this.detail,
    required this.muscles,
    required this.action,
    required this.icon,
    required this.onTap,
  });

  final Color color;
  final String eyebrow;
  final String title;
  final String detail;
  final Map<String, double> muscles;
  final String action;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const onArt = Colors.white;
    return SizedBox(
      height: 316,
      child: ArtTile(
        color: color,
        seed: title.length,
        radius: 32,
        child: Stack(
          children: [
            Positioned(
              right: 14,
              top: 18,
              child: BodyMap(
                levels: muscles,
                color: onArt,
                idle: onArt.withValues(alpha: 0.16),
                height: 142,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      eyebrow,
                      style: context.text.labelMedium?.copyWith(
                        color: onArt,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.headlineMedium?.copyWith(
                      color: onArt,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(color: onArt),
                  ),
                  const SizedBox(height: Gap.lg),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: onArt,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: onTap,
                    icon: Icon(icon),
                    label: Text(action),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
