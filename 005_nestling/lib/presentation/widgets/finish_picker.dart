import 'package:nestling/core/core.dart';

import '../../domain/furniture.dart';

/// Finish swatches with the chosen name.
class FinishPicker extends StatelessWidget {
  const FinishPicker({
    super.key,
    required this.piece,
    required this.selected,
    required this.onSelected,
  });

  final Furniture piece;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '${piece.material}, ${selected.toLowerCase()}',
        style: context.text.titleSmall,
      ),
      const SizedBox(height: Gap.sm),
      Row(
        spacing: 10,
        children: [
          for (final name in piece.finishes.keys)
            Semantics(
              button: true,
              selected: name == selected,
              label: name,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onSelected(name),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Color(piece.finishValue(name)),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      width: name == selected ? 3 : 1,
                      color: name == selected
                          ? context.colors.onSurface
                          : context.colors.outlineVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ],
  );
}
