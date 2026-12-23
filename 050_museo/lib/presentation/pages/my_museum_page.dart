import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../../domain/tour.dart';
import '../../domain/visit.dart';
import '../guide_context.dart';
import '../widgets/audio_player.dart';
import '../widgets/bits.dart';
import '../widgets/painting.dart';
import 'album_page.dart';
import 'artwork_page.dart';
import 'passport_page.dart';
import 'ticket_page.dart';

/// Passport, albums, notes and tickets.
class MyMuseumPage extends StatelessWidget {
  const MyMuseumPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My museum')),
    bottomNavigationBar: const MiniPlayer(),
    body: CollectionView<Album>(
      builder: (context, albums) {
        context.watch<CollectionCubit<Artwork>>();
        final notes = [...context.watch<CollectionCubit<ArtNote>>().items]
          ..sort((a, b) => b.date.compareTo(a.date));
        final tickets = [...context.watch<CollectionCubit<Ticket>>().items]
          ..sort((a, b) => b.at.compareTo(a.at));
        final works = context.read<CollectionCubit<Artwork>>();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            const _PassportCard(),
            SectionHeader(
              'Albums',
              actionLabel: 'New album',
              onAction: () =>
                  context.sheet<void>((_) => const AlbumNameSheet()),
            ),
            SizedBox(
              height: 196,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: albums.length,
                separatorBuilder: (_, _) => const SizedBox(width: 14),
                itemBuilder: (_, i) => _AlbumTile(album: albums[i]),
              ),
            ),
            if (notes.isNotEmpty) const SectionHeader('Notes'),
            for (final n in notes)
              if (works.byId(n.id) case final work?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    padding: const EdgeInsets.all(12),
                    onTap: () =>
                        context.push<void>(ArtworkPage(artworkId: work.id)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 54, height: 62, child: Painting(work)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                n.text,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.bodyLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${work.title}, ${Fmt.dayMonth(n.date)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.bodySmall?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            if (tickets.isNotEmpty) const SectionHeader('Tickets'),
            for (final t in tickets)
              RowTile(
                leading: IconBadge(
                  Icons.confirmation_number_outlined,
                  color: t.isUpcoming(DateTime.now())
                      ? context.colors.primary
                      : null,
                ),
                title: Fmt.weekday(t.at),
                subtitle: '${Fmt.time(t.at)}, ${t.party.label}',
                trailing: Text(
                  t.cancelled
                      ? 'Cancelled'
                      : t.isUpcoming(DateTime.now())
                      ? 'Valid'
                      : 'Used',
                  style: context.text.labelLarge,
                ),
                onTap: () => context.push<void>(TicketPage(ticketId: t.id)),
              ),
          ],
        );
      },
    ),
  );
}

class _PassportCard extends StatelessWidget {
  const _PassportCard();

  @override
  Widget build(BuildContext context) {
    final works = context.watch<CollectionCubit<Artwork>>().items;
    final rooms = passport(works, context.watchSeen());
    final seen = rooms.values.fold(0, (sum, r) => sum + r.$1);
    final complete = rooms.values.where((r) => r.$1 == r.$2).length;
    return Material(
      color: const Color(0xFF3B1D10),
      child: InkWell(
        onTap: () => context.push<void>(const PassportPage()),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              ProgressRing(
                value: works.isEmpty ? 0 : seen / works.length,
                size: 88,
                thickness: 8,
                color: const Color(0xFFD9B878),
                child: Text(
                  '$seen',
                  style: context.text.headlineMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Passport',
                      style: context.text.headlineSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '$seen of ${works.length} works seen\n'
                      '$complete of ${rooms.length} rooms complete',
                      style: context.text.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlbumTile extends StatelessWidget {
  const _AlbumTile({required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final works = context.worksOf(album.works);
    return InkWell(
      onTap: () => context.push<void>(AlbumPage(albumId: album.id)),
      child: SizedBox(
        width: 140,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 140,
              height: 140,
              child: works.isEmpty
                  ? ColoredBox(
                      color: context.colors.outlineVariant,
                      child: const Icon(Icons.photo_album_outlined, size: 34),
                    )
                  : works.length < 4
                  ? Painting(works.first)
                  : GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 2,
                      crossAxisSpacing: 2,
                      padding: EdgeInsets.zero,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [for (final w in works.take(4)) Painting(w)],
                    ),
            ),
            const SizedBox(height: 8),
            Text(
              album.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
            Text(
              '${works.length} works',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
