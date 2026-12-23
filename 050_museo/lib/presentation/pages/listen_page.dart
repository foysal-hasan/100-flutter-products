import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../cubits/audio_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/audio_player.dart';
import '../widgets/painting.dart';

/// Full-screen narration. The current sentence is highlighted; tapping one
/// jumps to it.
class ListenPage extends StatelessWidget {
  const ListenPage({super.key, required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final cues = transcriptCues(artwork.story, artwork.audioSeconds);
    final large = context.watch<SettingsCubit>().state.largeText;
    return Scaffold(
      appBar: AppBar(title: Text('No. ${artwork.stop}')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: AudioPlayer(artwork: artwork),
        ),
      ),
      body: BlocBuilder<AudioCubit, AudioState>(
        builder: (context, audio) {
          final active = audio.artwork?.id == artwork.id;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              SizedBox(height: 200, child: Painting(artwork)),
              const SizedBox(height: Gap.lg),
              Text(artwork.title, style: context.text.headlineSmall),
              Text(
                '${artwork.artist}, ${artwork.year}',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Gap.lg),
              for (final cue in cues)
                InkWell(
                  onTap: () {
                    final cubit = context.read<AudioCubit>();
                    if (!active) cubit.toggle(artwork);
                    cubit.seek(cue.start);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(
                      cue.text,
                      style: context.text.titleLarge?.copyWith(
                        fontSize: large ? 24 : 19,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                        color:
                            active &&
                                audio.position >= cue.start &&
                                audio.position < cue.end
                            ? context.colors.primary
                            : context.colors.onSurface.withValues(
                                alpha: active && audio.position >= cue.end
                                    ? 0.45
                                    : 0.8,
                              ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
