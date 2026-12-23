import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../../domain/playlist.dart';
import '../music_context.dart';
import '../pages/album_page.dart';
import '../pages/artist_page.dart';
import 'covers.dart';
import 'playlist_form.dart';

/// Everything that can be done with a song.
class TrackMenu extends StatelessWidget {
  const TrackMenu(this.track, {super.key});

  final Track track;

  @override
  Widget build(BuildContext context) {
    void close(VoidCallback action) {
      context.pop<void>();
      action();
    }

    return Column(
      children: [
        Row(
          children: [
            SizedBox.square(dimension: 60, child: Cover(track)),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(track.title, style: context.text.titleLarge),
                  Text('${track.artist} · ${track.bpm} BPM'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        _Item(
          Icons.playlist_play_rounded,
          'Play next',
          () => close(() {
            context.player.enqueue([track], next: true);
            context.toast('Plays next');
          }),
        ),
        _Item(
          Icons.queue_music_rounded,
          'Add to queue',
          () => close(() {
            context.player.enqueue([track]);
            context.toast('Added to queue');
          }),
        ),
        _Item(
          Icons.playlist_add_rounded,
          'Add to playlist',
          () => close(
            () => context.sheet<void>((_) => AddToPlaylistSheet(track)),
          ),
        ),
        _Item(
          Icons.sensors_rounded,
          'Start radio',
          () => close(() {
            context.player.startRadio(track);
            context.toast('${track.title} radio');
          }),
        ),
        _Item(
          Icons.album_outlined,
          'Go to album',
          () => close(
            () => context.push<void>(AlbumPage(albumId: track.albumId)),
          ),
        ),
        _Item(
          Icons.person_outline_rounded,
          'Go to artist',
          () => close(
            () => context.push<void>(ArtistPage(artistId: track.artistId)),
          ),
        ),
      ],
    );
  }
}

class _Item extends StatelessWidget {
  const _Item(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(label),
    onTap: onTap,
  );
}

class AddToPlaylistSheet extends StatelessWidget {
  const AddToPlaylistSheet(this.track, {super.key});

  final Track track;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Add to playlist', style: context.text.titleLarge),
      const SizedBox(height: Gap.sm),
      for (final playlist in context.all<Playlist>())
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(playlist.name),
          subtitle: Text('${playlist.trackIds.length} songs'),
          value: playlist.trackIds.contains(track.id),
          onChanged: (_) =>
              context.store<Playlist>().update(playlist.toggled(track.id)),
        ),
      const SizedBox(height: Gap.sm),
      OutlinedButton.icon(
        onPressed: () => context.sheet<void>(
          (_) => PlaylistForm(initialTrackIds: [track.id]),
        ),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New playlist'),
      ),
    ],
  );
}
