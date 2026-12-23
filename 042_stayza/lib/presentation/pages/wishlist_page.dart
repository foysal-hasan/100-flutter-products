import 'package:stayza/core/core.dart';

import '../../domain/wishlist.dart';
import '../stay_context.dart';
import '../widgets/listing_card.dart';
import '../widgets/save_sheet.dart';

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key, required this.wishlistId});

  final String wishlistId;

  Future<void> _rename(BuildContext context, Wishlist list) async {
    final cubit = context.read<WishlistCubit>();
    final name = await context.sheet<String>(
      (_) => WishlistNameSheet(title: 'Rename wishlist', name: list.name),
    );
    if (name != null) await cubit.update(list.renamed(name));
  }

  Future<void> _delete(BuildContext context, Wishlist list) async {
    final cubit = context.read<WishlistCubit>();
    context
      ..undoable('${list.name} deleted', () => cubit.add(list))
      ..pop<void>();
    await cubit.remove(list.id);
  }

  Future<void> _remove(
    BuildContext context,
    Wishlist list,
    String listingId,
  ) async {
    final cubit = context.read<WishlistCubit>();
    context.undoable('Removed from ${list.name}', () => cubit.update(list));
    await cubit.update(list.toggled(listingId));
  }

  @override
  Widget build(BuildContext context) {
    final list = context.select((WishlistCubit c) => c.byId(wishlistId));
    if (list == null) return const Scaffold();
    final cubit = context.watch<ListingCubit>();
    final homes = [for (final id in list.listingIds) ?cubit.byId(id)];
    return Scaffold(
      appBar: AppBar(
        title: Text(list.name),
        actions: [
          IconButton(
            tooltip: 'Rename wishlist',
            onPressed: () => _rename(context, list),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete wishlist',
            onPressed: () => _delete(context, list),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: homes.isEmpty
          ? EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'This list is empty',
              message: 'Save homes with the heart and pick this list.',
              actionLabel: 'Back to wishlists',
              onAction: context.pop,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                Text(
                  '${plural(homes.length, 'home')} from '
                  '${whole(homes.map((h) => h.nightly).reduce((a, b) => a < b ? a : b))} '
                  'a night',
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                for (final home in homes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ListingRow(
                      home,
                      trailing: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            whole(home.nightly),
                            style: context.text.titleSmall,
                          ),
                          IconButton(
                            tooltip: 'Remove ${home.title}',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _remove(context, list, home.id),
                            icon: Icon(
                              Icons.favorite_rounded,
                              color: context.colors.primary,
                            ),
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
