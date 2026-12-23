import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../../domain/tour.dart';
import '../cubits/settings_cubit.dart';
import '../guide_context.dart';
import '../widgets/album_sheet.dart';
import '../widgets/audio_player.dart';
import '../widgets/bits.dart';
import '../widgets/note_sheet.dart';
import '../widgets/painting.dart';
import '../widgets/work_tiles.dart';
import 'artist_page.dart';
import 'exhibition_page.dart';
import 'listen_page.dart';
import 'room_route_page.dart';
import 'zoom_page.dart';

class ArtworkPage extends StatelessWidget {
  const ArtworkPage({super.key, required this.artworkId});

  final String artworkId;

  @override
  Widget build(BuildContext context) {
    final works = context.watch<CollectionCubit<Artwork>>();
    final art = works.byId(artworkId);
    if (art == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(icon: Icons.image_outlined, title: 'Not found'),
      );
    }
    final saved = context.watch<CollectionCubit<Album>>().items.any(
      (a) => a.works.contains(art.id),
    );
    final seen = context.watchSeen().contains(art.id);
    final large = context.watch<SettingsCubit>().state.largeText;
    final show = context.watch<CollectionCubit<Exhibition>>().byId(
      art.exhibitionId,
    );
    final nearby = works.items
        .where((a) => a.roomId == art.roomId && a.id != art.id)
        .take(3);
    return Scaffold(
      appBar: AppBar(
        title: Text('No. ${art.stop}'),
        actions: [
          IconButton(
            tooltip: seen ? 'Remove from passport' : 'Mark as seen',
            onPressed: () => context.toggleSeen(art),
            icon: Icon(
              seen ? Icons.verified_rounded : Icons.verified_outlined,
              color: seen ? context.colors.tertiary : null,
            ),
          ),
          IconButton(
            tooltip: 'Save to an album',
            onPressed: () =>
                context.sheet<void>((_) => AlbumSheet(artwork: art)),
            icon: Icon(
              saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GestureDetector(
            onTap: () => context.push<void>(ZoomPage(artwork: art)),
            child: SizedBox(height: 290, child: FramedPainting(art)),
          ),
          const SizedBox(height: Gap.xl),
          Text(art.title, style: context.text.headlineLarge),
          const SizedBox(height: 6),
          InkWell(
            onTap: () => context.push<void>(ArtistPage(artistId: art.artistId)),
            child: Text(
              '${art.artist}, ${art.year}',
              style: context.text.titleMedium?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
          Text(
            '${art.material}, ${art.size}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          AppCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 6),
            child: Column(
              children: [
                AudioPlayer(artwork: art),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        context.push<void>(ListenPage(artwork: art)),
                    child: const Text('Read along'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            art.story,
            style: context.text.bodyLarge?.copyWith(
              height: 1.6,
              fontSize: large ? 20 : null,
            ),
          ),
          const SizedBox(height: Gap.lg),
          _NoteCard(artwork: art),
          const SizedBox(height: Gap.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  RowTile(
                    leading: const IconBadge(Icons.near_me_outlined),
                    title: context.roomName(art.roomId),
                    subtitle: 'Show me the way',
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        context.push<void>(RoomRoutePage(toRoom: art.roomId)),
                  ),
                  if (show != null) ...[
                    const Divider(indent: 58),
                    RowTile(
                      leading: const IconBadge(Icons.museum_outlined),
                      title: show.title,
                      subtitle: 'Part of this exhibition',
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          context.push<void>(ExhibitionPage(showId: show.id)),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (nearby.isNotEmpty) const SectionHeader('In the same room'),
          for (final a in nearby) WorkRow(a),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.artwork});

  final Artwork artwork;

  @override
  Widget build(BuildContext context) {
    final note = context.watch<CollectionCubit<ArtNote>>().byId(artwork.id);
    void edit() =>
        context.sheet<void>((_) => NoteSheet(artwork: artwork, existing: note));
    if (note == null) {
      return OutlinedButton.icon(
        onPressed: edit,
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('Write a note'),
      );
    }
    return AppCard(
      color: context.colors.tertiary.withValues(alpha: 0.13),
      onTap: edit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            note.text,
            style: context.text.titleLarge?.copyWith(
              fontSize: 17,
              height: 1.4,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your note, ${Fmt.date(note.date)}',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
