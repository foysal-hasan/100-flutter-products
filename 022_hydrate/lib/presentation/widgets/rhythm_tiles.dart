import 'package:hydrate/core/core.dart';

import '../../domain/rhythm.dart';
import '../cubits/prefs_cubit.dart';

/// Rows that edit wake-up and bedtime.
class RhythmTiles extends StatelessWidget {
  const RhythmTiles({super.key});

  Future<void> _pick(BuildContext context, {required bool wake}) async {
    final cubit = context.read<PrefsCubit>();
    final rhythm = cubit.state.rhythm;
    final minutes = wake ? rhythm.wake : rhythm.sleep;
    final picked = await showTimePicker(
      context: context,
      helpText: wake ? 'I wake up at' : 'I go to bed at',
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked == null) return;
    final value = picked.hour * 60 + picked.minute;
    final next = Rhythm(
      wake: wake ? value : rhythm.wake,
      sleep: wake ? rhythm.sleep : value,
    );
    if (next.awakeMinutes < 6 * 60) {
      if (context.mounted) context.toast('Leave at least 6 hours awake');
      return;
    }
    cubit.save(cubit.state.copyWith(rhythm: next));
  }

  static String _format(int minutes) =>
      Fmt.time(DateTime(2024, 1, 1, 0, minutes));

  @override
  Widget build(BuildContext context) {
    final rhythm = context.select((PrefsCubit c) => c.state.rhythm);
    return Column(
      children: [
        ListTile(
          title: const Text('Wake up'),
          trailing: Text(_format(rhythm.wake), style: context.text.titleMedium),
          onTap: () => _pick(context, wake: true),
        ),
        const Divider(indent: 16),
        ListTile(
          title: const Text('Bedtime'),
          trailing: Text(
            _format(rhythm.sleep),
            style: context.text.titleMedium,
          ),
          onTap: () => _pick(context, wake: false),
        ),
      ],
    );
  }
}
