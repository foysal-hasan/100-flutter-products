import 'package:tuneloft/core/core.dart';

import '../cubits/player_cubit.dart';
import '../music_context.dart';

class SleepSheet extends StatelessWidget {
  const SleepSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final left = context.watch<PlayerCubit>().state.sleepLeft;
    void choose(Duration? duration) {
      context.player.sleepAfter(duration);
      context.pop<void>();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sleep timer', style: context.text.titleLarge),
        Text(
          left == null
              ? 'Music pauses after the time you choose.'
              : 'Pausing in ${Fmt.clock(left)}',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        for (final minutes in const [10, 20, 30, 45, 60])
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('$minutes minutes'),
            onTap: () => choose(Duration(minutes: minutes)),
          ),
        if (left != null)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => choose(null),
              child: const Text('Turn off'),
            ),
          ),
      ],
    );
  }
}
