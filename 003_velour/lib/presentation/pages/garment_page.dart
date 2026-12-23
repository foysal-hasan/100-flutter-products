import 'package:velour/core/core.dart';

import '../../domain/bag.dart';
import '../../domain/garment.dart';
import '../../domain/look.dart';
import '../../domain/measurements.dart';
import '../cubits/bag_cubit.dart';
import '../widgets/garment_art.dart';
import '../widgets/house_widgets.dart';
import '../widgets/look_card.dart';
import '../widgets/swatches.dart';
import 'bag_page.dart';
import 'look_editor_page.dart';
import 'measurements_page.dart';

class GarmentPage extends StatefulWidget {
  const GarmentPage({super.key, required this.garmentId, this.colour});

  final String garmentId;
  final String? colour;

  @override
  State<GarmentPage> createState() => _GarmentPageState();
}

class _GarmentPageState extends State<GarmentPage> {
  late String? _colour = widget.colour;
  String? _size;

  Future<void> _add(Garment piece, String colour, String size) async {
    final isAdded = await context.read<BagCubit>().addLine(
      BagLine(
        id: BagLine.idFor(piece.id, colour, size),
        garmentId: piece.id,
        name: piece.name,
        colour: colour,
        size: size,
        unitPrice: piece.price,
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(isAdded ? 'Added to bag' : 'Already in your bag'),
          action: SnackBarAction(
            label: 'View bag',
            onPressed: () {
              if (mounted) context.push<void>(const BagPage());
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final piece = context.watch<CollectionCubit<Garment>>().byId(
      widget.garmentId,
    );
    if (piece == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.checkroom_outlined,
          title: 'This piece has left the collection',
        ),
      );
    }
    final colour = _colour ?? piece.colours.keys.first;
    final advised = context
        .watch<CollectionCubit<Measurements>>()
        .items
        .firstOrNull
        ?.sizeFor(piece.cut);
    final isOneSize = piece.stock.length == 1;
    final size = isOneSize ? piece.stock.keys.first : _size;
    final looks = context
        .watch<CollectionCubit<Look>>()
        .items
        .where((l) => l.pieces.values.any((p) => p.garmentId == piece.id))
        .toList();
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(piece.collection),
        actions: [
          SaveButton(garmentId: piece.id),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Container(
            height: 348,
            color: paper,
            padding: const EdgeInsets.all(18),
            alignment: Alignment.center,
            child: GarmentArt(
              cut: piece.cut,
              colour: Color(piece.colourValue(colour)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Gap.md,
                  children: [
                    Expanded(
                      child: Text(
                        piece.name,
                        style: context.text.headlineMedium,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        Fmt.money(piece.price, decimals: 0),
                        style: context.text.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.sm),
                Text(piece.description, style: context.text.bodyLarge),
                const SizedBox(height: Gap.xl),
                Text(colour, style: context.text.titleSmall),
                const SizedBox(height: Gap.sm),
                Swatches(
                  piece: piece,
                  selected: colour,
                  onSelected: (name) => setState(() => _colour = name),
                ),
                if (!isOneSize) ...[
                  const SizedBox(height: Gap.xl),
                  _SizePicker(
                    piece: piece,
                    selected: _size,
                    advised: advised,
                    onSelected: (value) => setState(() => _size = value),
                  ),
                ],
                ChapterTitle(
                  'Wear it with',
                  actionLabel: 'Build a look',
                  onAction: () => context.push<void>(
                    LookEditorPage(
                      start: {
                        piece.cut.slot: LookPiece(
                          garmentId: piece.id,
                          colour: colour,
                        ),
                      },
                    ),
                  ),
                ),
                if (looks.isEmpty)
                  Text(
                    'None of your looks uses this piece yet.',
                    style: context.text.bodyLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  )
                else
                  SizedBox(
                    height: 236,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: looks.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 14),
                      itemBuilder: (context, index) =>
                          SizedBox(width: 156, child: LookCard(looks[index])),
                    ),
                  ),
                ChapterTitle(piece.fabric),
                for (final rule in piece.care)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(rule, style: context.text.bodyLarge),
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: size == null || piece.left(size) <= 0
              ? null
              : () => _add(piece, colour, size),
          child: Text(
            piece.isSoldOut
                ? 'Sold out'
                : size == null
                ? 'Choose a size'
                : 'Add to bag',
          ),
        ),
      ),
    );
  }
}

class _SizePicker extends StatelessWidget {
  const _SizePicker({
    required this.piece,
    required this.selected,
    required this.advised,
    required this.onSelected,
  });

  final Garment piece;
  final String? selected;
  final String? advised;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final left = selected == null ? 0 : piece.left(selected!);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text('Size', style: context.text.titleSmall)),
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
              onPressed: () => context.push<void>(const MeasurementsPage()),
              child: Text(
                advised == null ? 'Find my size' : 'We suggest $advised',
                style: const TextStyle(decoration: TextDecoration.underline),
              ),
            ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final size in piece.stock.keys)
              ChoiceChip(
                label: Text(
                  size,
                  style: TextStyle(
                    color: size == selected
                        ? context.colors.onPrimary
                        : piece.left(size) > 0
                        ? context.colors.onSurface
                        : context.colors.onSurfaceVariant,
                    decoration: piece.left(size) > 0
                        ? null
                        : TextDecoration.lineThrough,
                  ),
                ),
                selected: size == selected,
                onSelected: piece.left(size) > 0
                    ? (_) => onSelected(size)
                    : null,
              ),
          ],
        ),
        if (selected != null && left <= 2) ...[
          const SizedBox(height: Gap.sm),
          Text(
            left == 1 ? 'The last one in $selected' : 'Two left in $selected',
            style: context.text.bodyMedium,
          ),
        ],
      ],
    );
  }
}
