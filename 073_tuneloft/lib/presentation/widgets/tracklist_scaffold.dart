import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../music_context.dart';
import 'mini_player.dart';
import 'track_widgets.dart';

/// Page of songs with artwork, title and play buttons over a colour wash.
class TracklistScaffold extends StatelessWidget {
  const TracklistScaffold({
    super.key,
    required this.title,
    required this.tracks,
    required this.art,
    required this.tint,
    this.subtitle,
    this.onSubtitleTap,
    this.actions = const [],
    this.children = const [],
    this.isNumbered = false,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onSubtitleTap;
  final List<Track> tracks;
  final Widget art;
  final Color tint;
  final List<Widget> actions;

  /// Shown after the songs.
  final List<Widget> children;
  final bool isNumbered;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBodyBehindAppBar: true,
    appBar: AppBar(backgroundColor: Colors.transparent, actions: actions),
    bottomNavigationBar: const MiniPlayer(),
    body: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: const Alignment(0, .1),
          colors: [tint.withValues(alpha: .55), tint.withValues(alpha: 0)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Center(
              child: Container(
                width: 204,
                height: 204,
                decoration: const BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x66000000),
                      blurRadius: 28,
                      offset: Offset(0, 14),
                    ),
                  ],
                ),
                child: art,
              ),
            ),
            const SizedBox(height: Gap.xl),
            Text(title, style: context.text.headlineMedium),
            if (subtitle != null && subtitle!.isNotEmpty)
              InkWell(
                onTap: onSubtitleTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    subtitle!,
                    style: context.text.titleSmall?.copyWith(
                      color: onSubtitleTap == null
                          ? context.colors.onSurfaceVariant
                          : context.colors.primary,
                    ),
                  ),
                ),
              ),
            Text(
              songCount(tracks),
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.lg),
            PlayButtons(tracks, source: title),
            const SizedBox(height: Gap.md),
            for (var i = 0; i < tracks.length; i++)
              TrackTile(
                tracks: tracks,
                index: i,
                source: title,
                isNumbered: isNumbered,
              ),
            ...children,
          ],
        ),
      ),
    ),
  );
}
