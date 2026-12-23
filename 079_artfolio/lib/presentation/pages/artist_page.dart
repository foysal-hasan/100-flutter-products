import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_actions.dart';
import '../widgets/art_frame.dart';

class ArtistPage extends StatelessWidget {
  const ArtistPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final gallery = context.watchGallery();
    final artist = gallery.artist(id);
    if (artist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Artist not found',
        ),
      );
    }
    final works = gallery.worksBy(id);
    final likes = works.fold<int>(0, (sum, w) => sum + gallery.likesOf(w));
    final isFollowed = gallery.isFollowed(id);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Row(
            children: [
              Avatar(artist.name, size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(artist.name, style: context.text.headlineSmall),
                    if (artist.city.isNotEmpty)
                      Text(
                        artist.city,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (artist.bio.isNotEmpty)
            Text(artist.bio, style: context.text.bodyLarge),
          const SizedBox(height: 14),
          Text(
            [
              if (id != meId)
                '${Fmt.number(gallery.followersOf(artist))} followers',
              '${works.length} works',
              '${Fmt.number(likes)} likes',
            ].join('   '),
            style: context.text.titleSmall,
          ),
          if (id != meId) ...[
            const SizedBox(height: 16),
            isFollowed
                ? OutlinedButton(
                    onPressed: () => context.toggleFollow(artist),
                    child: const Text('Following'),
                  )
                : FilledButton(
                    onPressed: () => context.toggleFollow(artist),
                    child: const Text('Follow'),
                  ),
          ],
          const SizedBox(height: 24),
          if (works.isEmpty)
            const EmptyState(
              icon: Icons.image_outlined,
              title: 'No published works',
            )
          else
            ArtWall(gallery: gallery, works: works),
        ],
      ),
    );
  }
}
