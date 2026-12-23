import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';
import '../../domain/wishlist.dart';
import '../stay_context.dart';
import '../widgets/home_art.dart';
import '../widgets/save_sheet.dart';
import 'wishlist_page.dart';

class WishlistsPage extends StatelessWidget {
  const WishlistsPage({super.key});

  Future<void> _create(BuildContext context) async {
    final cubit = context.read<WishlistCubit>();
    final name = await context.sheet<String>(
      (_) => const WishlistNameSheet(title: 'New wishlist'),
    );
    if (name != null) await cubit.add(Wishlist(id: newId(), name: name));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Wishlists'),
      actions: [
        IconButton(
          tooltip: 'New wishlist',
          onPressed: () => _create(context),
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: 6),
      ],
    ),
    body: CollectionView<Wishlist>(
      empty: EmptyState(
        icon: Icons.favorite_border_rounded,
        title: 'Nothing saved yet',
        message: 'Tap the heart on a home to start your first list.',
        actionLabel: 'Browse homes',
        onAction: () => AppShell.goTo(context, 0),
      ),
      builder: (context, lists) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        itemCount: lists.length,
        separatorBuilder: (_, _) => const SizedBox(height: 22),
        itemBuilder: (_, i) => _WishlistCard(lists[i]),
      ),
    ),
  );
}

class _WishlistCard extends StatelessWidget {
  const _WishlistCard(this.list);

  final Wishlist list;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<ListingCubit>();
    final homes = [for (final id in list.listingIds) ?cubit.byId(id)];
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => context.push<void>(WishlistPage(wishlistId: list.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(height: 180, child: _Collage(homes)),
          ),
          const SizedBox(height: 10),
          Text(list.name, style: context.text.titleMedium),
          Text(
            homes.isEmpty
                ? 'Empty'
                : '${plural(homes.length, 'home')}, '
                      '${{for (final h in homes) h.city}.take(3).join(', ')}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Collage extends StatelessWidget {
  const _Collage(this.homes);

  final List<Listing> homes;

  @override
  Widget build(BuildContext context) {
    if (homes.isEmpty) {
      return ColoredBox(
        color: context.colors.primary.withValues(alpha: 0.10),
        child: Center(
          child: Icon(
            Icons.favorite_border_rounded,
            size: 40,
            color: context.colors.primary,
          ),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 3,
      children: [
        Expanded(flex: 2, child: HomeArt(homes.first)),
        if (homes.length > 1)
          Expanded(
            child: Column(
              spacing: 3,
              children: [
                for (final home in homes.skip(1).take(2))
                  Expanded(child: HomeArt(home)),
              ],
            ),
          ),
      ],
    );
  }
}
