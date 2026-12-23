import 'package:tablevine/core/core.dart';

import '../../domain/venue.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/venue_art.dart';
import 'venue_page.dart';

class SavedPage extends StatelessWidget {
  const SavedPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Wish list')),
    body: CollectionView<Venue>(
      builder: (context, venues) {
        final saved = venues.where((v) => v.isSaved).toList();
        if (saved.isEmpty) {
          return EmptyState(
            icon: Icons.bookmark_border_rounded,
            title: 'Nothing on the list',
            message: 'Save places you hear about before you forget them.',
            actionLabel: 'Explore',
            onAction: () => AppShell.goTo(context, 0),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          itemCount: saved.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.lg),
          itemBuilder: (context, i) => _SavedCard(saved[i]),
        );
      },
    ),
  );
}

class _SavedCard extends StatelessWidget {
  const _SavedCard(this.venue);

  final Venue venue;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(VenuePage(id: venue.id)),
      child: Row(
        children: [
          SizedBox(width: 118, height: 134, child: VenueArt(venue, radius: 0)),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 4, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          venue.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove ${venue.name}',
                        color: context.colors.primary,
                        onPressed: () {
                          context.toggleSaved(venue);
                          final cubit = context.read<CollectionCubit<Venue>>();
                          context.undoBar(
                            '${venue.name} removed',
                            () => cubit.update(venue),
                          );
                        },
                        icon: const Icon(Icons.bookmark_rounded),
                      ),
                    ],
                  ),
                  Text(
                    '${venue.cuisine}, ${priceLabel(venue.priceLevel)}',
                    style: muted,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    venue.privateNote.isEmpty ? venue.about : venue.privateNote,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
