import 'package:podwave/core/core.dart';

import '../../domain/playback.dart';
import '../../domain/podcast.dart';
import '../listener_context.dart';

/// Playback overrides for one show.
class ShowSettingsPage extends StatelessWidget {
  const ShowSettingsPage({super.key, required this.showId});

  final String showId;

  @override
  Widget build(BuildContext context) {
    final show = context.watch<CollectionCubit<Show>>().byId(showId);
    final cubit = context.watch<CollectionCubit<ShowSettings>>();
    final settings = cubit.byId(showId) ?? ShowSettings(id: showId);
    void save(ShowSettings next) =>
        cubit.byId(showId) == null ? cubit.add(next) : cubit.update(next);
    return Scaffold(
      appBar: AppBar(title: Text(show?.title ?? 'Show settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(
            'These choices apply the next time an episode of this show starts.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('Speed'),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final speed in <double?>[null, ...Playback.speeds])
                ChoiceChip(
                  label: Text(
                    speed == null
                        ? 'Default (${context.prefs.defaultSpeed}x)'
                        : '${speed}x',
                    style: TextStyle(
                      color: settings.speed == speed
                          ? context.colors.onPrimary
                          : null,
                    ),
                  ),
                  selected: settings.speed == speed,
                  onSelected: (_) =>
                      save(settings.copyWith(speed: () => speed)),
                ),
            ],
          ),
          const SectionHeader('Skip the usual parts'),
          _SkipCard(
            title: 'Intro',
            seconds: settings.introSkip,
            onChanged: (s) => save(settings.copyWith(introSkip: s)),
          ),
          const SizedBox(height: Gap.md),
          _SkipCard(
            title: 'Credits',
            seconds: settings.outroSkip,
            onChanged: (s) => save(settings.copyWith(outroSkip: s)),
          ),
          const SectionHeader('New episodes'),
          Card(
            child: SwitchListTile(
              title: const Text('Add to queue automatically'),
              subtitle: const Text('Checked whenever you open PodWave'),
              value: settings.autoQueue,
              onChanged: (v) => save(settings.copyWith(autoQueue: v)),
            ),
          ),
          const SizedBox(height: Gap.xl),
          TextButton(
            onPressed: settings.isDefault
                ? null
                : () => save(ShowSettings(id: showId)),
            child: const Text('Restore defaults'),
          ),
        ],
      ),
    );
  }
}

class _SkipCard extends StatelessWidget {
  const _SkipCard({
    required this.title,
    required this.seconds,
    required this.onChanged,
  });

  final String title;
  final int seconds;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: context.text.titleMedium)),
            Text(seconds == 0 ? 'Off' : '$seconds seconds'),
          ],
        ),
        Slider(
          max: 120,
          divisions: 24,
          value: seconds.toDouble(),
          label: '$seconds s',
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    ),
  );
}
