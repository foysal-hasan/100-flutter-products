import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../widgets/work_tiles.dart';

class ArtistPage extends StatelessWidget {
  const ArtistPage({super.key, required this.artistId});

  final String artistId;

  @override
  Widget build(BuildContext context) {
    final artist = context.watch<CollectionCubit<Artist>>().byId(artistId);
    if (artist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_outline_rounded,
          title: 'Artist not found',
        ),
      );
    }
    final works =
        context
            .watch<CollectionCubit<Artwork>>()
            .items
            .where((a) => a.artistId == artistId)
            .toList()
          ..sort((a, b) => a.year.compareTo(b.year));
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(artist.name, style: context.text.displaySmall),
          const SizedBox(height: 4),
          Text(
            '${artist.place}, ${artist.years}',
            style: context.text.titleMedium?.copyWith(
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            artist.bio,
            style: context.text.bodyLarge?.copyWith(height: 1.6),
          ),
          SectionHeader(
            works.length == 1
                ? 'One work on view'
                : '${works.length} works on view',
          ),
          GridView.extent(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            maxCrossAxisExtent: 220,
            mainAxisSpacing: 22,
            crossAxisSpacing: 16,
            childAspectRatio: 0.74,
            children: [for (final w in works) WorkCell(w)],
          ),
        ],
      ),
    );
  }
}
