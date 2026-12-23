import 'package:tuneloft/core/core.dart';

import '../cubits/preferences_cubit.dart';
import '../music_context.dart';
import 'equalizer_page.dart';

class TuneloftSettingsPage extends StatelessWidget {
  const TuneloftSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const SettingsPage(
    appName: 'TuneLoft',
    sections: [_PlaybackSection()],
    privacy: [
      'Playlists and history are visible only to you.',
      'Mixes and suggestions are computed on this device.',
      'Clearing your history also resets your mixes.',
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
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Crossfade', style: context.text.bodyLarge),
                  ),
                  Text(
                    prefs.crossfade == 0 ? 'Off' : '${prefs.crossfade} seconds',
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                max: 12,
                divisions: 12,
                label: '${prefs.crossfade} s',
                value: prefs.crossfade.toDouble(),
                onChanged: (v) {
                  cubit.save(prefs.copyWith(crossfade: v.round()));
                  context.player.updateCrossfade();
                },
              ),
            ],
          ),
        ),
        SwitchListTile(
          title: const Text('Keep playing similar songs'),
          subtitle: const Text('When your queue ends'),
          value: prefs.autoplay,
          onChanged: (v) => cubit.save(prefs.copyWith(autoplay: v)),
        ),
        SwitchListTile(
          title: const Text('Lyrics in the player'),
          value: prefs.lyricsInPlayer,
          onChanged: (v) => cubit.save(prefs.copyWith(lyricsInPlayer: v)),
        ),
        ListTile(
          title: const Text('Equalizer'),
          subtitle: Text(prefs.equalizer.isOn ? prefs.equalizer.preset : 'Off'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => context.push<void>(const EqualizerPage()),
        ),
      ],
    );
  }
}
