import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../guide_context.dart';
import '../widgets/bits.dart';
import '../widgets/show_cover.dart';
import '../widgets/work_tiles.dart';
import 'room_route_page.dart';
import 'ticket_form_page.dart';

class ExhibitionPage extends StatelessWidget {
  const ExhibitionPage({super.key, required this.showId});

  final String showId;

  @override
  Widget build(BuildContext context) {
    final show = context.watch<CollectionCubit<Exhibition>>().byId(showId);
    if (show == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.museum_outlined,
          title: 'Exhibition not found',
        ),
      );
    }
    final now = DateTime.now();
    final works = context
        .watch<CollectionCubit<Artwork>>()
        .items
        .where((a) => a.exhibitionId == show.id)
        .toList();
    final seen = works.where((w) => context.watchSeen().contains(w.id)).length;
    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            spacing: 10,
            children: [
              if (show.isOnView(now))
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        context.push<void>(RoomRoutePage(toRoom: show.roomId)),
                    child: const Text('Take me there'),
                  ),
                ),
              Expanded(
                child: FilledButton(
                  onPressed: () => context.push<void>(
                    TicketFormPage(show: show.ticketed ? show : null),
                  ),
                  child: const Text('Book tickets'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 340,
            pinned: true,
            backgroundColor: context.colors.surface,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton(
                tooltip: 'Back',
                style: IconButton.styleFrom(
                  backgroundColor: context.colors.surfaceContainerLowest,
                ),
                onPressed: () => context.pop<void>(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: ShowCover(
                show,
                tappable: false,
                topInset: 48 + MediaQuery.paddingOf(context).top,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
            sliver: SliverList.list(
              children: [
                Text(
                  show.essay,
                  style: context.text.bodyLarge?.copyWith(height: 1.6),
                ),
                const SizedBox(height: Gap.lg),
                AppCard(
                  child: Column(
                    children: [
                      InfoRow('Where', context.roomName(show.roomId)),
                      InfoRow(
                        'On view',
                        '${Fmt.dayMonth(show.opens)} to '
                            '${Fmt.date(show.closes)}',
                      ),
                      InfoRow('Curator', show.curator),
                      InfoRow(
                        'Admission',
                        show.ticketed ? 'Extra ticket' : 'Included',
                      ),
                    ],
                  ),
                ),
                if (works.isEmpty) ...[
                  const SectionHeader('Works'),
                  const Text('The list of works appears when the show opens.'),
                ] else ...[
                  SectionHeader('Works, $seen of ${works.length} seen'),
                  for (final a in works) WorkRow(a),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
