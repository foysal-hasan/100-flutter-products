import 'package:bookclub/core/core.dart';

import '../../domain/club.dart';
import '../../domain/reading_room.dart';
import '../room_scope.dart';
import '../widgets/book_cover.dart';
import 'club_page.dart';
import 'edit_club_page.dart';

class ClubsPage extends StatefulWidget {
  const ClubsPage({super.key});

  @override
  State<ClubsPage> createState() => _ClubsPageState();
}

class _ClubsPageState extends State<ClubsPage> {
  final _search = TextEditingController();
  String _genre = 'All';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Clubs'),
      actions: [
        IconButton(
          tooltip: 'Start a club',
          onPressed: () => context.push<void>(const EditClubPage()),
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
        const SizedBox(width: Gap.sm),
      ],
    ),
    body: CollectionView<Club>(
      builder: (context, items) {
        final room = context.watchRoom();
        final needle = _search.text.trim().toLowerCase();
        final clubs = items.where((c) {
          final book = room.book(c.bookId);
          return (_genre == 'All' || c.genre == _genre) &&
              '${c.name} ${c.about} ${book?.title} ${book?.author}'
                  .toLowerCase()
                  .contains(needle);
        }).toList();
        final mine = clubs.where((c) => c.joined).toList();
        final others = clubs.where((c) => !c.joined).toList()
          ..sort((a, b) => b.members.compareTo(a.members));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            SearchField(
              controller: _search,
              hint: 'Club, book or author',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Gap.md),
            ChoiceChips<String>(
              values: [
                'All',
                ...{for (final c in items) c.genre},
              ],
              selected: _genre,
              onSelected: (g) => setState(() => _genre = g),
            ),
            if (clubs.isEmpty)
              EmptyState(
                icon: Icons.groups_rounded,
                title: 'No club for this yet',
                message: 'Start one and pick the first book.',
                actionLabel: 'Clear search',
                onAction: () => setState(() {
                  _search.clear();
                  _genre = 'All';
                }),
              ),
            if (mine.isNotEmpty) const SectionHeader('Your clubs'),
            for (final c in mine) _ClubRow(club: c, room: room),
            if (others.isNotEmpty) const SectionHeader('Open to new readers'),
            for (final c in others) _ClubRow(club: c, room: room),
          ],
        );
      },
    ),
  );
}

class _ClubRow extends StatelessWidget {
  const _ClubRow({required this.club, required this.room});

  final Club club;
  final ReadingRoom room;

  @override
  Widget build(BuildContext context) {
    final book = room.book(club.bookId);
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: AppCard(
        onTap: () => context.push<void>(ClubPage(clubId: club.id)),
        child: Row(
          children: [
            if (book != null) BookCover(book: book, width: 62),
            const SizedBox(width: Gap.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    club.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    club.about,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: Gap.sm),
                  Row(
                    children: [
                      Flexible(
                        child: Pill(
                          club.hostId == room.meId ? 'You host' : club.genre,
                        ),
                      ),
                      const SizedBox(width: Gap.sm),
                      Flexible(
                        child: Text(
                          '${club.members} readers',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
