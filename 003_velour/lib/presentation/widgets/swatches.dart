import 'package:velour/core/core.dart';

import '../../domain/garment.dart';

/// Colour dots of a garment.
class Swatches extends StatelessWidget {
  const Swatches({
    super.key,
    required this.piece,
    required this.selected,
    required this.onSelected,
  });

  final Garment piece;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 12,
    children: [
      for (final name in piece.colours.keys)
        Semantics(
          button: true,
          selected: name == selected,
          label: name,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onSelected(name),
            child: Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: name == selected ? 1.6 : 1,
                  color: name == selected
                      ? context.colors.onSurface
                      : Colors.transparent,
                ),
              ),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(piece.colourValue(name)),
                  border: Border.all(color: context.colors.outlineVariant),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
