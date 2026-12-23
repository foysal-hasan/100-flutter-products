import 'package:podwave/core/core.dart';

import '../../domain/playback.dart';
import '../cubits/preferences_cubit.dart';
import '../listener_context.dart';

class PodwaveSettingsPage extends StatelessWidget {
  const PodwaveSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const SettingsPage(
    appName: 'PodWave',
    sections: [_PlaybackSection(), _DownloadSection(), _GoalSection()],
    privacy: [
      'Your history and bookmarks are visible only to you.',
      'Shows see anonymous follower counts, never your name.',
      'Statistics are computed on this device.',
    ],
  );
}

class _PlaybackSection extends StatelessWidget {
  const _PlaybackSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PreferencesCubit>();
    return SettingsSection(
      title: 'Playback',
      children: [
        _Choice<double>(
          title: 'Default speed',
          value: prefs.defaultSpeed,
          options: Playback.speeds,
          labelOf: (s) => '${s}x',
          onChanged: (v) => cubit.save(prefs.copyWith(defaultSpeed: v)),
        ),
        _Choice<int>(
          title: 'Skip back',
          value: prefs.backSeconds,
          options: const [5, 10, 15, 30],
          labelOf: (s) => '$s seconds',
          onChanged: (v) => cubit.save(prefs.copyWith(backSeconds: v)),
        ),
        _Choice<int>(
          title: 'Skip forward',
          value: prefs.forwardSeconds,
          options: const [15, 30, 45, 60],
          labelOf: (s) => '$s seconds',
          onChanged: (v) => cubit.save(prefs.copyWith(forwardSeconds: v)),
        ),
      ],
    );
  }
}

class _DownloadSection extends StatelessWidget {
  const _DownloadSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PreferencesCubit>();
    return SettingsSection(
      title: 'Downloads',
      children: [
        _Choice<int>(
          title: 'Storage limit',
          value: prefs.storageLimit,
          options: const [150, 250, 500, 1000, 2000],
          labelOf: (m) => '$m MB',
          onChanged: (v) => cubit.save(prefs.copyWith(storageLimit: v)),
        ),
        SwitchListTile(
          title: const Text('Remove once played'),
          value: prefs.deleteWhenPlayed,
          onChanged: (v) => cubit.save(prefs.copyWith(deleteWhenPlayed: v)),
        ),
      ],
    );
  }
}

class _GoalSection extends StatelessWidget {
  const _GoalSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    return SettingsSection(
      title: 'Goal',
      children: [
        _Choice<int>(
          title: 'Weekly listening',
          value: prefs.weeklyGoal,
          options: const [60, 120, 180, 300, 420],
          labelOf: (m) => longDuration(Duration(minutes: m)),
          onChanged: (v) => context.read<PreferencesCubit>().save(
            prefs.copyWith(weeklyGoal: v),
          ),
        ),
      ],
    );
  }
}

/// Settings row that opens a menu of options.
class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
  });

  final String title;
  final T value;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => PopupMenuButton<T>(
    tooltip: title,
    initialValue: value,
    onSelected: onChanged,
    position: PopupMenuPosition.under,
    itemBuilder: (_) => [
      for (final option in options)
        PopupMenuItem(value: option, child: Text(labelOf(option))),
    ],
    child: ListTile(
      title: Text(title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            labelOf(value),
            style: context.text.titleSmall?.copyWith(
              color: context.colors.primary,
            ),
          ),
          const Icon(Icons.expand_more_rounded),
        ],
      ),
    ),
  );
}
