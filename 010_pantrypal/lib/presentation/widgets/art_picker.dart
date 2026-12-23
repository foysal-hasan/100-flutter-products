import 'package:pantrypal/core/core.dart';

import 'product_art.dart';

/// Chooses the drawing of a product.
class ArtPicker extends StatelessWidget {
  const ArtPicker({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String selected;
  final ValueChanged<String> onSelected;

  static const _arts = [
    'milk', 'pot', 'eggs', 'butter', 'cheese', 'meat', 'fish', 'apple',
    'banana', 'lemon', 'tomato', 'carrot', 'leaves', 'onion', 'bread',
    'bag', 'pasta', 'tin', 'jar', 'frozen', 'juice', 'pack', 'soap', 'roll', //
  ];

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 74,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: _arts.length,
      separatorBuilder: (_, _) => const SizedBox(width: Gap.sm),
      itemBuilder: (context, i) {
        // The current choice comes first.
        final art = i == 0
            ? selected
            : _arts.where((a) => a != selected).elementAtOrNull(i - 1);
        if (art == null) return const SizedBox.shrink();
        return Semantics(
          button: true,
          selected: art == selected,
          label: 'Picture: $art',
          child: GestureDetector(
            onTap: () => onSelected(art),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  width: 2.5,
                  color: art == selected
                      ? context.colors.primary
                      : Colors.transparent,
                ),
              ),
              child: ProductTile(art, size: 62),
            ),
          ),
        );
      },
    ),
  );
}
