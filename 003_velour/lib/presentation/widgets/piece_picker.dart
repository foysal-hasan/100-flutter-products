import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import '../../domain/look.dart';
import '../../domain/wardrobe.dart';
import '../house_desk.dart';
import 'garment_art.dart';

/// Result of [PiecePicker]; a null [piece] empties the slot.
class PieceChoice {
  const PieceChoice(this.piece);

  final LookPiece? piece;
}

/// Pieces for one slot in every colour, owned ones first.
class PiecePicker extends StatelessWidget {
  const PiecePicker({super.key, required this.slot, this.current});

  final LookSlot slot;
  final LookPiece? current;

  @override
  Widget build(BuildContext context) {
    final owned = {for (final item in watchWardrobe(context)) item.id};
    bool isOwned(LookPiece p) =>
        owned.contains(WardrobeItem.idFor(p.garmentId, p.colour));
    final options = [
      for (final garment in context.watch<CollectionCubit<Garment>>().items)
        if (garment.cut.slot == slot)
          for (final colour in garment.colours.keys)
            (garment, LookPiece(garmentId: garment.id, colour: colour)),
    ];
    final sorted = [
      ...options.where((o) => isOwned(o.$2)),
      ...options.where((o) => !isOwned(o.$2)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(slot.label, style: context.text.titleLarge)),
            if (current != null)
              TextButton(
                onPressed: () => context.pop(const PieceChoice(null)),
                child: const Text('Leave empty'),
              ),
          ],
        ),
        const SizedBox(height: Gap.md),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 130,
            mainAxisExtent: 184,
            crossAxisSpacing: 10,
            mainAxisSpacing: 12,
          ),
          itemCount: sorted.length,
          itemBuilder: (context, index) {
            final (garment, piece) = sorted[index];
            return InkWell(
              onTap: () => context.pop(PieceChoice(piece)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: paper,
                        border: piece == current
                            ? Border.all(
                                width: 2,
                                color: context.colors.tertiary,
                              )
                            : null,
                      ),
                      child: GarmentArt(
                        cut: garment.cut,
                        colour: Color(garment.colourValue(piece.colour)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    garment.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelMedium,
                  ),
                  Text(
                    isOwned(piece) ? 'Owned' : piece.colour,
                    maxLines: 1,
                    style: context.text.labelSmall?.copyWith(
                      color: isOwned(piece)
                          ? context.colors.tertiary
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
