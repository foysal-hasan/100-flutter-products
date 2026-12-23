import 'package:pulsefit/core/core.dart';

import '../../domain/plan.dart';
import '../../domain/workout.dart';
import '../pages/program_page.dart';
import '../pages/workout_detail_page.dart';
import 'program_card.dart';

class PlanDayCard extends StatelessWidget {
  const PlanDayCard({super.key, required this.day, this.program});

  final PlannedDay day;
  final Program? program;

  Future<void> _assign(BuildContext context) async {
    final plan = context.read<CollectionCubit<PlanDay>>();
    final programs = context.read<CollectionCubit<Program>>().items;
    final picked = await context.sheet<Program>(
      (_) => _ProgramPicker(weekday: day.date, programs: programs),
    );
    if (picked == null) return;
    final entry = PlanDay(
      weekday: day.date.weekday,
      programId: picked.id,
      since: DateTime.now(),
    );
    await (day.plan == null ? plan.add(entry) : plan.update(entry));
  }

  void _open(BuildContext context) {
    if (day.log != null) {
      context.push<void>(WorkoutDetailPage(logId: day.log!.id));
    } else if (program != null) {
      context.push<void>(ProgramPage(programId: program!.id));
    } else {
      _assign(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = context.read<CollectionCubit<PlanDay>>();
    final isToday = day.date.isSameDay(DateTime.now());
    final title = day.log?.title ?? program?.title ?? 'Rest';
    final minutes = day.log?.minutes ?? program?.estimatedMinutes;
    return AppCard(
      onTap: () => _open(context),
      padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
      child: Row(
        children: [
          SizedBox(
            width: 42,
            child: Column(
              children: [
                Text(
                  Fmt.pattern('EEE', day.date),
                  style: context.text.labelMedium?.copyWith(
                    color: isToday
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${day.date.day}',
                  style: context.text.titleLarge?.copyWith(
                    color: isToday ? context.colors.primary : null,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 4,
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: program == null
                  ? context.colors.outlineVariant
                  : Color(program!.color),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  day.status == DayStatus.rest
                      ? 'Tap to add a session'
                      : '${day.status.label}'
                            '${minutes == null ? '' : ' · $minutes min'}',
                  style: context.text.bodySmall?.copyWith(
                    color: switch (day.status) {
                      DayStatus.done => const Color(0xFF2FB673),
                      DayStatus.missed => context.colors.error,
                      DayStatus.today => context.colors.primary,
                      _ => context.colors.onSurfaceVariant,
                    },
                  ),
                ),
              ],
            ),
          ),
          if (day.plan == null)
            IconButton(
              tooltip: 'Add session on ${Fmt.pattern('EEEE', day.date)}',
              onPressed: () => _assign(context),
              icon: const Icon(Icons.add_rounded),
            )
          else
            PopupMenuButton<VoidCallback>(
              tooltip: '${Fmt.pattern('EEEE', day.date)} options',
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: () => _assign(context),
                  child: const Text('Change program'),
                ),
                if (day.log == null)
                  PopupMenuItem(
                    value: () => plan.update(day.plan!.toggleSkip(day.date)),
                    child: Text(
                      day.status == DayStatus.skipped
                          ? 'Undo skip'
                          : 'Skip this week',
                    ),
                  ),
                PopupMenuItem(
                  value: () => plan.remove(day.plan!.id),
                  child: const Text('Make it a rest day'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ProgramPicker extends StatelessWidget {
  const _ProgramPicker({required this.weekday, required this.programs});

  final DateTime weekday;
  final List<Program> programs;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Every ${Fmt.pattern('EEEE', weekday)}',
        style: context.text.titleLarge,
      ),
      const SizedBox(height: Gap.lg),
      for (final program in programs)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: ProgramCard(program, onTap: () => context.pop(program)),
        ),
    ],
  );
}
