import 'package:artfolio/core/core.dart';

import '../cubits/gallery_actions.dart';
import '../cubits/studio_cubit.dart';
import '../widgets/art_canvas.dart';
import '../widgets/art_frame.dart';
import 'artwork_page.dart';
import 'studio_page.dart';

/// Brief, rules and ranked entries.
class ChallengePage extends StatelessWidget {
  const ChallengePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final gallery = context.watchGallery();
    final challenge = gallery.challenge(id);
    if (challenge == null) return Scaffold(appBar: AppBar());
    final isOpen = challenge.isOpen(DateTime.now());
    final entries = gallery.entriesOf(id);
    return Scaffold(
      appBar: AppBar(),
      bottomNavigationBar: isOpen
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: FilledButton(
                  onPressed: () {
                    context.read<StudioCubit>().enter(challenge);
                    context.push<void>(const StudioPage());
                  },
                  child: const Text('Make an entry'),
                ),
              ),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Text(challenge.title, style: context.text.displaySmall),
          const SizedBox(height: 10),
          Text(
            challenge.brief,
            style: context.text.titleMedium?.copyWith(
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          for (final rule in challenge.rules)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: context.colors.tertiary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(rule, style: context.text.bodyLarge)),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text(
            isOpen
                ? 'Entries close ${Fmt.weekday(challenge.endsAt)} at '
                      '${Fmt.time(challenge.endsAt)}'
                : 'Closed ${Fmt.date(challenge.endsAt)}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: EmptyState(
                icon: Icons.flag_outlined,
                title: 'No entries yet',
                message: 'The wall is yours. Be the first.',
              ),
            )
          else ...[
            SectionHeader(isOpen ? 'Leading now' : 'Winner'),
            InkWell(
              onTap: () =>
                  context.push<void>(ArtworkPage(id: entries.first.id)),
              child: AspectRatio(
                aspectRatio: 1.25,
                child: ArtCanvas(entries.first.recipe),
              ),
            ),
            const SizedBox(height: 10),
            for (final (i, entry) in entries.indexed)
              ArtRow(
                leading: '${i + 1}',
                work: entry,
                subtitle: gallery.artistName(entry.artistId),
                trailing: TextButton.icon(
                  onPressed: isOpen && !entry.isMine
                      ? () => context.toggleLike(entry)
                      : null,
                  icon: Icon(
                    gallery.isLiked(entry.id)
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 20,
                  ),
                  label: Text('${gallery.likesOf(entry)}'),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
