import 'package:kidscount/core/core.dart';

import '../../domain/skill.dart';
import '../../domain/sticker.dart';
import '../family_context.dart';
import '../widgets/big_button.dart';
import '../widgets/kid_bar.dart';
import '../widgets/sticker_view.dart';
import '../widgets/world_painter.dart';
import 'sticker_shop_page.dart';

/// Picture that children decorate with the stickers they bought.
class StickersPage extends StatefulWidget {
  const StickersPage({super.key});

  @override
  State<StickersPage> createState() => _StickersPageState();
}

class _StickersPageState extends State<StickersPage> {
  String? _selected;

  /// Sticker being dragged, with its position before it is saved.
  OwnedSticker? _dragged;

  void _save(OwnedSticker sticker) =>
      context.read<CollectionCubit<OwnedSticker>>().update(sticker);

  @override
  Widget build(BuildContext context) {
    final family = context.watchFamily();
    final all = family.myStickers;
    final placed = [
      for (final s in all)
        if (s.isPlaced) _dragged?.id == s.id ? _dragged! : s,
    ];
    final box = all.where((s) => !s.isPlaced).toList();
    final selected = placed.where((s) => s.id == _selected).firstOrNull;
    final world = family.level?.world ?? World.meadow;
    return Scaffold(
      appBar: const KidBar(),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: LayoutBuilder(
                  builder: (context, area) => GestureDetector(
                    onTap: () => setState(() => _selected = null),
                    child: CustomPaint(
                      painter: WorldPainter(world: world),
                      child: Stack(
                        children: [
                          for (final s in placed)
                            _placed(s, area.biggest, s.id == _selected),
                          if (all.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: Pill(
                                  'Buy a sticker with your stars',
                                  color: Color(0xFF14532D),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 72,
              child: selected == null
                  ? _Tray(
                      stickers: box,
                      onTap: (s) {
                        context.buzz();
                        _save(s.placedAt(0.5, 0.5));
                        setState(() => _selected = s.id);
                      },
                    )
                  : _tools(selected),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: BigButton(
                label: 'Sticker shop',
                icon: Icons.storefront_rounded,
                color: Play.purple,
                onTap: () => context.push<void>(const StickerShopPage()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placed(OwnedSticker s, Size area, bool isSelected) {
    final size = 62 * s.scale;
    return Positioned(
      key: ValueKey(s.id),
      left: s.x! * area.width - size / 2 - 6,
      top: s.y! * area.height - size / 2 - 6,
      child: GestureDetector(
        onTap: () => setState(() => _selected = s.id),
        onPanStart: (_) => setState(() {
          _selected = s.id;
          _dragged = s;
        }),
        onPanUpdate: (d) => setState(() {
          final now = _dragged ?? s;
          _dragged = now.placedAt(
            now.x! + d.delta.dx / area.width,
            now.y! + d.delta.dy / area.height,
          );
        }),
        onPanEnd: (_) {
          if (_dragged case final moved?) _save(moved);
          setState(() => _dragged = null);
        },
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              width: 2,
              color: isSelected ? Colors.white : Colors.transparent,
            ),
          ),
          child: StickerView(s.stickerId, size: size),
        ),
      ),
    );
  }

  Widget _tools(OwnedSticker s) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 14,
    children: [
      for (final (tooltip, icon, action) in <(String, IconData, VoidCallback?)>[
        (
          'Smaller',
          Icons.remove_rounded,
          s.scale > 0.7 ? () => _save(s.scaled(s.scale - 0.2)) : null,
        ),
        (
          'Bigger',
          Icons.add_rounded,
          s.scale < 2.2 ? () => _save(s.scaled(s.scale + 0.2)) : null,
        ),
        (
          'Back into the box',
          Icons.inventory_2_rounded,
          () {
            _save(s.inBox);
            setState(() => _selected = null);
          },
        ),
      ])
        IconButton.filled(
          tooltip: tooltip,
          iconSize: 32,
          style: IconButton.styleFrom(minimumSize: const Size(64, 64)),
          onPressed: action,
          icon: Icon(icon),
        ),
    ],
  );
}

class _Tray extends StatelessWidget {
  const _Tray({required this.stickers, required this.onTap});

  final List<OwnedSticker> stickers;
  final ValueChanged<OwnedSticker> onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: context.colors.outlineVariant, width: 2),
    ),
    child: stickers.isEmpty
        ? Center(
            child: Text(
              'Drag your stickers around',
              style: context.text.titleSmall,
            ),
          )
        : ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(10),
            children: [
              for (final s in stickers)
                Semantics(
                  button: true,
                  label: 'Place ${s.stickerId}',
                  child: GestureDetector(
                    onTap: () => onTap(s),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: StickerView(s.stickerId, size: 48),
                    ),
                  ),
                ),
            ],
          ),
  );
}
