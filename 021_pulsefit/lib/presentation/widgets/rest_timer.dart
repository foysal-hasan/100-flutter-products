import 'package:pulsefit/core/core.dart';

import '../cubits/session_cubit.dart';

class RestTimer extends StatelessWidget {
  const RestTimer({super.key, required this.seconds, required this.total});

  final int seconds;
  final int total;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SessionCubit>();
    return Column(
      children: [
        ProgressRing(
          value: total == 0 ? 0 : seconds / total,
          size: 190,
          thickness: 14,
          color: context.colors.tertiary,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Rest', style: context.text.titleSmall),
              Text(
                Fmt.clock(Duration(seconds: seconds)),
                style: context.text.displaySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.md),
        Text(
          'Next: ${cubit.exercise.name}, set '
          '${cubit.state.completed(cubit.exercise.name) + 1} of ${cubit.target(cubit.exercise)}',
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.lg),
        Row(
          spacing: Gap.md,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: cubit.extendRest,
                child: const Text('+15 s'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: cubit.skipRest,
                child: const Text('Skip rest'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
