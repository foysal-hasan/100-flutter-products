import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/pantry_item.dart';
import '../../domain/storage_spot.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../pages/item_page.dart';
import 'product_art.dart';

IconData spotIcon(SpotKind kind) => switch (kind) {
  SpotKind.fridge => Icons.kitchen_rounded,
  SpotKind.freezer => Icons.ac_unit_rounded,
  SpotKind.cupboard => Icons.door_sliding_outlined,
  SpotKind.counter => Icons.countertops_outlined,
};

/// Products standing on drawn boards, several rows when needed.
class ShelfUnit extends StatelessWidget {
  const ShelfUnit({super.key, required this.kind, required this.items});

  final SpotKind kind;
  final List<PantryItem> items;

  static const _cell = 84.0;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (Color back, Color board) = switch ((kind, dark)) {
      (SpotKind.fridge, false) => (
        const Color(0xFFE6F1F4),
        const Color(0xFFB8D3DB),
      ),
      (SpotKind.fridge, true) => (
        const Color(0xFF1F2B30),
        const Color(0xFF41565E),
      ),
      (SpotKind.freezer, false) => (
        const Color(0xFFE2ECFA),
        const Color(0xFFB4C9E8),
      ),
      (SpotKind.freezer, true) => (
        const Color(0xFF1E2636),
        const Color(0xFF42516F),
      ),
      (_, false) => (const Color(0xFFF6ECDD), const Color(0xFFD3A873)),
      (_, true) => (const Color(0xFF2B241C), const Color(0xFF6E5233)),
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = (constraints.maxWidth / _cell).floor().clamp(3, 9);
        return ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: ColoredBox(
            color: back,
            child: Column(
              children: [
                for (var start = 0; start < items.length; start += perRow) ...[
                  Row(
                    children: [
                      for (var i = start; i < start + perRow; i++)
                        Expanded(
                          child: i < items.length
                              ? _ShelfItem(items[i])
                              : const SizedBox.shrink(),
                        ),
                    ],
                  ),
                  Container(height: 9, color: board),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ShelfItem extends StatelessWidget {
  const _ShelfItem(this.item);

  final PantryItem item;

  @override
  Widget build(BuildContext context) {
    final soon = context.select((PreferencesCubit c) => c.state.soonDays);
    final freshness = item.freshness(Clock.now(), soon);
    final urgent =
        freshness == Freshness.soon || freshness == Freshness.expired;
    return Semantics(
      button: true,
      label: '${item.name}, ${amountLabel(item.quantity, item.unit)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => context.push<void>(ItemPage(id: item.id)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 1.5,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  color: urgent
                      ? freshnessColor(freshness)
                      : context.colors.surfaceContainerLow,
                ),
                child: Text(
                  '${item.quantity}',
                  style: context.text.labelSmall?.copyWith(
                    color: urgent ? Colors.white : null,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelSmall?.copyWith(fontSize: 10.5),
              ),
              const SizedBox(height: 5),
              ProductArt(item.art, size: 52, faded: item.quantity == 0),
            ],
          ),
        ),
      ),
    );
  }
}
