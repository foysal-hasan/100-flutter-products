import 'package:velour/core/core.dart';

import '../../domain/garment.dart';
import '../widgets/garment_art.dart';
import '../widgets/house_widgets.dart';
import 'garment_page.dart';

/// Full-screen editorial spreads, one piece at a time.
class LookbookPage extends StatefulWidget {
  const LookbookPage({super.key});

  @override
  State<LookbookPage> createState() => _LookbookPageState();
}

class _LookbookPageState extends State<LookbookPage> {
  String? _collection;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      centerTitle: true,
      title: const Text('Velour'),
      actions: const [InboxButton(), SizedBox(width: 8)],
    ),
    body: CollectionView<Garment>(
      builder: (context, all) {
        final pieces = all
            .where((p) => _collection == null || p.collection == _collection)
            .toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _CollectionTabs(
              names: {for (final piece in all) piece.collection}.toList(),
              selected: _collection,
              onSelected: (name) => setState(() => _collection = name),
            ),
            Expanded(
              child: PageView.builder(
                key: ValueKey(_collection),
                scrollDirection: Axis.vertical,
                itemCount: pieces.length,
                itemBuilder: (context, index) => _Spread(
                  pieces[index],
                  number: index + 1,
                  count: pieces.length,
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _CollectionTabs extends StatelessWidget {
  const _CollectionTabs({
    required this.names,
    required this.selected,
    required this.onSelected,
  });

  final List<String> names;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    child: Row(
      children: [
        for (final name in [null, ...names])
          InkWell(
            onTap: () => onSelected(name),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 1.5,
                      color: name == selected
                          ? context.colors.tertiary
                          : Colors.transparent,
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    name ?? 'The season',
                    style: context.text.bodyLarge?.copyWith(
                      color: name == selected
                          ? null
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Spread extends StatelessWidget {
  const _Spread(this.piece, {required this.number, required this.count});

  final Garment piece;
  final int number;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colour = Color(piece.colourValue(piece.colours.keys.first));
    const ink = Color(0xFF3A332A);
    void open() => context.push<void>(GarmentPage(garmentId: piece.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: open,
            child: ColoredBox(
              color: Color.lerp(paper, colour, 0.14)!,
              child: Stack(
                children: [
                  Positioned(
                    left: 20,
                    top: 14,
                    child: Text(
                      '$number',
                      style: context.text.displayMedium?.copyWith(
                        color: ink.withValues(alpha: 0.34),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: SaveButton(garmentId: piece.id, color: ink),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                      child: GarmentArt(cut: piece.cut, colour: colour),
                    ),
                  ),
                  if (number < count)
                    const Positioned(
                      right: 14,
                      bottom: 12,
                      child: Icon(
                        Icons.keyboard_double_arrow_down_rounded,
                        color: ink,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: Gap.lg,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      piece.headline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w400,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: Gap.xs),
                    Text(
                      '${piece.name}, ${Fmt.money(piece.price, decimals: 0)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium,
                    ),
                  ],
                ),
              ),
              OutlinedButton(onPressed: open, child: const Text('View')),
            ],
          ),
        ),
      ],
    );
  }
}
