import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import '../../domain/look.dart';
import '../../domain/wardrobe.dart';
import '../house_desk.dart';
import '../widgets/house_widgets.dart';
import '../widgets/look_art.dart';
import '../widgets/product_thumb.dart';
import 'booking_page.dart';
import 'garment_page.dart';
import 'look_editor_page.dart';

class LookPage extends StatelessWidget {
  const LookPage({super.key, required this.lookId});

  final String lookId;

  Future<void> _delete(BuildContext context, Look look) async {
    final looks = context.read<CollectionCubit<Look>>();
    final messenger = ScaffoldMessenger.of(context);
    context.pop<void>();
    if (!await looks.remove(look.id)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${look.name} deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => looks.add(look),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final look = context.watch<CollectionCubit<Look>>().byId(lookId);
    if (look == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.style_outlined,
          title: 'This look was deleted',
        ),
      );
    }
    final garments = context.watch<CollectionCubit<Garment>>();
    final toBuy = piecesToBuy(look, watchWardrobe(context));
    final harmony = harmonyOf([
      for (final piece in look.pieces.values)
        ?garments.byId(piece.garmentId)?.colourValue(piece.colour),
    ]);
    final cost = toBuy.fold<double>(
      0,
      (sum, piece) => sum + (garments.byId(piece.garmentId)?.price ?? 0),
    );
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit look',
            onPressed: () => context.push<void>(LookEditorPage(existing: look)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete look',
            onPressed: () => _delete(context, look),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SizedBox(height: 380, child: LookArt(look.pieces)),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(look.name, style: context.text.headlineMedium),
                Text(
                  look.occasion.label,
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (look.note.isNotEmpty) ...[
                  const SizedBox(height: Gap.md),
                  Text(
                    look.note,
                    style: context.text.titleMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
                ChapterTitle('Colour: ${harmony.label.toLowerCase()}'),
                Text(harmony.advice, style: context.text.bodyLarge),
                ChapterTitle(
                  toBuy.isEmpty
                      ? 'All yours already'
                      : '${toBuy.length} to find, '
                            '${Fmt.money(cost, decimals: 0)}',
                ),
                for (final piece in look.pieces.values)
                  if (garments.byId(piece.garmentId) case final garment?)
                    _PieceRow(
                      garment,
                      colour: piece.colour,
                      isOwned: !toBuy.contains(piece),
                    ),
                const SizedBox(height: Gap.sm),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () =>
                        context.push<void>(BookingPage(lookId: look.id)),
                    child: const Text('Show it to a stylist'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PieceRow extends StatelessWidget {
  const _PieceRow(this.garment, {required this.colour, required this.isOwned});

  final Garment garment;
  final String colour;
  final bool isOwned;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () =>
        context.push<void>(GarmentPage(garmentId: garment.id, colour: colour)),
    child: Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        spacing: 14,
        children: [
          ProductThumb(garmentId: garment.id, colour: colour),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(garment.name, style: context.text.titleSmall),
                Text(
                  colour,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            isOwned
                ? 'Owned'
                : garment.isSoldOut
                ? 'Sold out'
                : Fmt.money(garment.price, decimals: 0),
            style: context.text.titleSmall?.copyWith(
              color: isOwned ? context.colors.tertiary : null,
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: 20),
        ],
      ),
    ),
  );
}
