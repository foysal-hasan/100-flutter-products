import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../widgets/art_canvas.dart';
import '../widgets/room_view.dart';
import 'challenge_page.dart';
import 'exhibition_form_page.dart';
import 'exhibition_page.dart';

/// Exhibitions and challenges, current ones first.
class ShowsPage extends StatelessWidget {
  const ShowsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Shows'),
      actions: [
        IconButton(
          tooltip: 'Curate a show',
          onPressed: () => context.push<void>(const ExhibitionFormPage()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: CollectionView<Exhibition>(
      builder: (context, exhibitions) {
        final gallery = context.watchGallery();
        final now = DateTime.now();
        final challenges = [...gallery.challenges]
          ..sort(
            (a, b) => a.isOpen(now) == b.isOpen(now)
                ? a.endsAt.compareTo(b.endsAt)
                : a.isOpen(now)
                ? -1
                : 1,
          );
        int rank(Exhibition e) => switch (e.phaseAt(now)) {
          ShowPhase.open => 0,
          ShowPhase.upcoming => 1,
          ShowPhase.closed => 2,
        };
        final shows = [...exhibitions]
          ..sort((a, b) {
            final byPhase = rank(a).compareTo(rank(b));
            return byPhase != 0 ? byPhase : b.opensAt.compareTo(a.opensAt);
          });
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Text('Challenges', style: context.text.titleLarge),
            const SizedBox(height: 12),
            SizedBox(
              height: 172,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: challenges.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, i) =>
                    _ChallengeCard(gallery: gallery, challenge: challenges[i]),
              ),
            ),
            const SizedBox(height: 28),
            Text('Exhibitions', style: context.text.titleLarge),
            const SizedBox(height: 12),
            for (final show in shows)
              _ExhibitionCard(gallery: gallery, show: show),
          ],
        );
      },
    ),
  );
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.gallery, required this.challenge});

  final Gallery gallery;
  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final entries = gallery.entriesOf(challenge.id);
    final days = challenge.endsAt.difference(now).inDays;
    return InkWell(
      onTap: () => context.push<void>(ChallengePage(id: challenge.id)),
      child: SizedBox(
        width: 226,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (entries.isEmpty)
              const ColoredBox(color: Color(0xFF3A3A40))
            else
              ArtCanvas(entries.first.recipe),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x22000000), Color(0xDD000000)],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    challenge.title,
                    style: context.text.titleLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    challenge.isOpen(now)
                        ? '${days < 1
                                  ? 'Closes today'
                                  : days == 1
                                  ? '1 day left'
                                  : '$days days left'}, '
                              '${entries.length} entries'
                        : 'Closed, ${entries.length} entries',
                    style: context.text.bodyMedium?.copyWith(
                      color: Colors.white,
                    ),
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

class _ExhibitionCard extends StatelessWidget {
  const _ExhibitionCard({required this.gallery, required this.show});

  final Gallery gallery;
  final Exhibition show;

  @override
  Widget build(BuildContext context) {
    final phase = show.phaseAt(DateTime.now());
    final works = gallery.resolve(show.artworkIds);
    return Padding(
      padding: const EdgeInsets.only(bottom: 26),
      child: InkWell(
        onTap: () => context.push<void>(ExhibitionPage(id: show.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 178,
              color: Color(show.wall),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
              child: Row(
                spacing: 18,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final work in works.take(3))
                    Flexible(
                      child: FramedArt(
                        recipe: work.recipe,
                        frame: PrintFrame.white,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(show.title, style: context.text.titleLarge),
                ),
                Pill(
                  phase.label,
                  color: phase == ShowPhase.open
                      ? context.colors.tertiary
                      : context.colors.onSurfaceVariant,
                ),
              ],
            ),
            Text(
              '${works.length} works, curated by '
              '${gallery.artistName(show.curatorId)}',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
