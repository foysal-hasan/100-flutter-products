import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import '../../domain/look.dart';
import 'garment_art.dart';

/// Flat-lay of a look on paper. Empty slots stay empty.
class LookArt extends StatelessWidget {
  const LookArt(this.pieces, {super.key, this.onSlot});

  final Map<LookSlot, LookPiece> pieces;

  /// Makes slots tappable, and shows outlines where a piece is missing.
  final ValueChanged<LookSlot>? onSlot;

  /// Position and width in a 100 x 118 frame, by slot.
  static const _wide = {
    LookSlot.outer: (3.0, 6.0, 48.0),
    LookSlot.dress: (46.0, 5.0, 50.0),
    LookSlot.top: (49.0, 2.0, 40.0),
    LookSlot.bottom: (51.0, 47.0, 36.0),
    LookSlot.shoes: (22.0, 74.0, 30.0),
    LookSlot.bag: (2.0, 74.0, 25.0),
  };

  /// Used without outerwear, so the outfit stays centred.
  static const _light = {
    LookSlot.dress: (24.0, 4.0, 52.0),
    LookSlot.top: (29.0, 2.0, 42.0),
    LookSlot.bottom: (31.0, 50.0, 38.0),
    LookSlot.shoes: (68.0, 72.0, 31.0),
    LookSlot.bag: (2.0, 72.0, 28.0),
  };

  @override
  Widget build(BuildContext context) {
    final garments = context.watch<CollectionCubit<Garment>>();
    final layout = onSlot == null && !pieces.containsKey(LookSlot.outer)
        ? _light
        : _wide;
    final hasDress = pieces.containsKey(LookSlot.dress);
    final hasSeparates =
        pieces.containsKey(LookSlot.top) || pieces.containsKey(LookSlot.bottom);
    return ColoredBox(
      color: paper,
      child: FittedBox(
        child: SizedBox(
          width: 100,
          height: 118,
          child: Stack(
            children: [
              for (final MapEntry(key: slot, value: (left, top, width))
                  in layout.entries)
                if (pieces.containsKey(slot) ||
                    onSlot != null &&
                        !(slot == LookSlot.dress) &&
                        !(hasDress &&
                            !hasSeparates &&
                            (slot == LookSlot.top || slot == LookSlot.bottom)))
                  Positioned(
                    left: left,
                    top: top,
                    width: width,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onSlot == null ? null : () => onSlot!(slot),
                      child: _Slot(
                        slot,
                        piece: pieces[slot],
                        garment: garments.byId(pieces[slot]?.garmentId ?? ''),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot(this.slot, {required this.piece, required this.garment});

  final LookSlot slot;
  final LookPiece? piece;
  final Garment? garment;

  @override
  Widget build(BuildContext context) {
    if (piece != null && garment != null) {
      return GarmentArt(
        cut: garment!.cut,
        colour: Color(garment!.colourValue(piece!.colour)),
      );
    }
    return AspectRatio(
      aspectRatio: 100 / 150,
      child: Center(
        child: Semantics(
          button: true,
          label: 'Add ${slot.label.toLowerCase()}',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.add_rounded, size: 9, color: Color(0xFF7D6A4C)),
              Text(
                slot.label,
                style: const TextStyle(fontSize: 4.2, color: Color(0xFF6B5A40)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
