import 'package:plantora/core/core.dart';

import '../../domain/plant.dart';
import 'plant_art.dart';
import 'task_tile.dart';

/// What stands on a shelf and what the label under it says.
class ShelfItem {
  const ShelfItem({
    required this.species,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isUrgent = false,
    this.trailing,
  });

  final Plant species;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Highlights the subtitle.
  final bool isUrgent;
  final Widget? trailing;
}

/// Two plants standing on one wooden plank.
class PlantShelf extends StatelessWidget {
  const PlantShelf(this.items, {super.key});

  final List<ShelfItem> items;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            for (final item in items)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: item.onTap,
                  child: SizedBox(
                    height: 158,
                    child: Center(child: PlantArt(item.species)),
                  ),
                ),
              ),
            if (items.length == 1) const Spacer(),
          ],
        ),
      ),
      const _Plank(),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final item in items) Expanded(child: _Label(item)),
            if (items.length == 1) const Spacer(),
          ],
        ),
      ),
    ],
  );
}

class _Plank extends StatelessWidget {
  const _Plank();

  @override
  Widget build(BuildContext context) => Container(
    height: 12,
    margin: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(3),
      gradient: const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFD6A878), Color(0xFFA87547)],
      ),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 12,
          offset: Offset(0, 8),
        ),
      ],
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.item);

  final ShelfItem item;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: item.onTap,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: item.isUrgent
                        ? lateColor(context)
                        : context.colors.onSurfaceVariant,
                    fontWeight: item.isUrgent ? FontWeight.w700 : null,
                  ),
                ),
              ],
            ),
          ),
        ),
        ?item.trailing,
      ],
    ),
  );
}

/// Lazily lays [items] out in pairs.
class ShelfList extends StatelessWidget {
  const ShelfList(this.items, {super.key});

  final List<ShelfItem> items;

  @override
  Widget build(BuildContext context) => SliverList.builder(
    itemCount: (items.length / 2).ceil(),
    itemBuilder: (context, row) =>
        PlantShelf(items.skip(row * 2).take(2).toList()),
  );
}
