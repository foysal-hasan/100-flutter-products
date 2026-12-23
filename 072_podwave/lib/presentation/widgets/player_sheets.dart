import 'package:podwave/core/core.dart';

import '../../domain/playback.dart';
import '../../domain/podcast.dart';
import '../cubits/player_cubit.dart';
import '../listener_context.dart';

class SpeedSheet extends StatelessWidget {
  const SpeedSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlayerCubit>().state;
    final episode = state.current;
    if (episode == null) return const SizedBox.shrink();
    final cubit = context.watch<CollectionCubit<ShowSettings>>();
    final settings =
        cubit.byId(episode.showId) ?? ShowSettings(id: episode.showId);
    final show = context.showOf(episode);

    void remember(double? speed) {
      final next = settings.copyWith(speed: () => speed);
      cubit.byId(next.id) == null ? cubit.add(next) : cubit.update(next);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Speed', style: context.text.titleLarge),
        const SizedBox(height: Gap.md),
        ChoiceChips<double>(
          values: Playback.speeds,
          selected: state.speed,
          labelOf: (s) => '${s}x',
          onSelected: (speed) {
            context.player.setSpeed(speed);
            if (settings.speed != null) remember(speed);
          },
        ),
        const SizedBox(height: Gap.md),
        Text('Finishes in ${longDuration(state.timeLeft)} at this speed.'),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Always use for ${show?.title ?? 'this show'}'),
          value: settings.speed != null,
          onChanged: (v) => remember(v ? state.speed : null),
        ),
      ],
    );
  }
}

class SleepSheet extends StatelessWidget {
  const SleepSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<PlayerCubit>().state;
    void choose(VoidCallback action) {
      action();
      context.pop<void>();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Sleep timer', style: context.text.titleLarge),
        const SizedBox(height: Gap.xs),
        Text(
          state.sleepLeft != null
              ? 'Pausing in ${Fmt.clock(state.sleepLeft!)}'
              : state.sleepsAtEnd
              ? 'Pausing when this episode ends'
              : 'The timer counts only while audio plays.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.sm),
        for (final minutes in const [5, 15, 30, 45, 60])
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('$minutes minutes'),
            onTap: () => choose(
              () => context.player.sleepAfter(Duration(minutes: minutes)),
            ),
          ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('End of episode'),
          subtitle: Text(longDuration(state.timeLeft)),
          onTap: () => choose(() => context.player.sleepAfter(null)),
        ),
        if (state.hasSleepTimer)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => choose(context.player.cancelSleep),
              child: const Text('Turn off'),
            ),
          ),
      ],
    );
  }
}
