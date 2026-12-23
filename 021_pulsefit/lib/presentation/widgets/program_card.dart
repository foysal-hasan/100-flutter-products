import 'package:pulsefit/core/core.dart';

import '../../domain/workout.dart';
import '../pages/program_page.dart';

class ProgramCard extends StatelessWidget {
  const ProgramCard(this.program, {super.key, this.onTap});

  final Program program;

  /// Defaults to opening the program.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    onTap:
        onTap ?? () => context.push<void>(ProgramPage(programId: program.id)),
    child: Row(
      children: [
        SizedBox(
          width: 92,
          height: 104,
          child: ArtTile(
            color: Color(program.color),
            icon: programIcon(program.focus),
            seed: program.title.length,
          ),
        ),
        const SizedBox(width: Gap.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                program.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium,
              ),
              const SizedBox(height: Gap.xs),
              Text(
                '${program.estimatedMinutes} min · ${program.totalSets} sets',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Gap.sm),
              Row(
                spacing: 6,
                children: [
                  Flexible(child: Pill(program.level)),
                  if (program.custom)
                    Pill('Yours', color: context.colors.tertiary),
                ],
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.all(12),
          child: Icon(Icons.chevron_right_rounded),
        ),
      ],
    ),
  );
}

IconData programIcon(String focus) => switch (focus) {
  'Conditioning' => Icons.local_fire_department_rounded,
  'Core' => Icons.adjust_rounded,
  _ => Icons.fitness_center_rounded,
};
