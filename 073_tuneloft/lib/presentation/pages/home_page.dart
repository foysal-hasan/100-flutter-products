import 'package:tuneloft/core/core.dart';

import '../../domain/listening.dart';
import '../../domain/music.dart';
import '../../domain/playlist.dart';
import '../../domain/recommendations.dart';
import '../music_context.dart';
import '../widgets/covers.dart';
import '../widgets/mini_player.dart';
import '../widgets/track_widgets.dart';
import 'album_page.dart';
import 'history_page.dart';
import 'mix_page.dart';
import 'playlist_page.dart';
import 'releases_page.dart';
import 'tuneloft_settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static String _greeting(int hour) => hour < 5
      ? 'Still up'
      : hour < 12
      ? 'Good morning'
      : hour < 18
      ? 'Good afternoon'
      : 'Good evening';

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AccountCubit>().state.user;
    final releases = newReleases(
      context.all<Album>(),
      context.all<Artist>(),
      now: DateTime.now(),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${_greeting(DateTime.now().hour)}'
          '${user == null ? '' : ', ${user.name.split(' ').first}'}',
        ),
        actions: [
          IconButton(
            tooltip: 'New releases',
            onPressed: () => context.push<void>(const ReleasesPage()),
            icon: Badge.count(
              count: releases.length,
              isLabelVisible: releases.isNotEmpty,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const TuneloftSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: CollectionView<Track>(
        builder: (context, tracks) {
          final replay = context.replay(ReplayRange.month);
          final mixes = dailyMixes(replay, tracks);
          final recent = replay.recent;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              _QuickGrid(tracks),
              const SectionHeader('Made for you'),
              SizedBox(
                height: 212,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: mixes.length,
                  separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
                  itemBuilder: (context, i) => SizedBox(
                    width: 160,
                    child: SleeveCard(
                      art: CoverMosaic(mixes[i].tracks),
                      title: mixes[i].title,
                      subtitle: mixes[i].subtitle,
                      onTap: () => context.push<void>(MixPage(mix: mixes[i])),
                    ),
                  ),
                ),
              ),
              if (releases.isNotEmpty) ...[
                SectionHeader(
                  'New from artists you follow',
                  actionLabel: 'All',
                  onAction: () => context.push<void>(const ReleasesPage()),
                ),
                _Release(releases.first),
              ],
              SectionHeader(
                'Recently played',
                actionLabel: recent.isEmpty ? null : 'History',
                onAction: () => context.push<void>(const HistoryPage()),
              ),
              if (recent.isEmpty)
                const Text('Songs you play will show up here.'),
              for (var i = 0; i < recent.length && i < 6; i++)
                TrackTile(tracks: recent, index: i, source: 'Recently played'),
            ],
          );
        },
      ),
    );
  }
}

/// Two columns of shortcuts: liked songs, playlists and saved albums.
class _QuickGrid extends StatelessWidget {
  const _QuickGrid(this.tracks);

  final List<Track> tracks;

  @override
  Widget build(BuildContext context) {
    final playlists = context.all<Playlist>().take(3);
    final albums = context.all<Album>().where((a) => a.isSaved).take(3);
    return GridView(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisExtent: 58,
        mainAxisSpacing: Gap.sm,
        crossAxisSpacing: Gap.sm,
      ),
      children: [
        for (final playlist in playlists)
          _QuickTile(
            art: CoverMosaic(playlist.resolve(tracks), radius: 0),
            title: playlist.name,
            onTap: () =>
                context.push<void>(PlaylistPage(playlistId: playlist.id)),
          ),
        for (final album in albums)
          _QuickTile(
            art: Sleeve(
              motif: album.motif,
              colorValue: album.colorValue,
              radius: 0,
            ),
            title: album.title,
            onTap: () => context.push<void>(AlbumPage(albumId: album.id)),
          ),
      ],
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.art,
    required this.title,
    required this.onTap,
  });

  final Widget art;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    onTap: onTap,
    child: Row(
      children: [
        AspectRatio(aspectRatio: 1, child: art),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall?.copyWith(fontSize: 13, height: 1.2),
          ),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
  );
}

class _Release extends StatelessWidget {
  const _Release(this.album);

  final Album album;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(Gap.md),
    onTap: () => context.push<void>(AlbumPage(albumId: album.id)),
    child: Row(
      children: [
        SizedBox.square(
          dimension: 96,
          child: Sleeve(motif: album.motif, colorValue: album.colorValue),
        ),
        const SizedBox(width: Gap.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${album.artist} · ${Fmt.ago(album.releasedAt)}',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Text(album.title, style: context.text.titleLarge),
              const SizedBox(height: 4),
              Text(album.note, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    ),
  );
}
