import 'package:kidscount/core/core.dart';

import '../../domain/sticker.dart';
import '../family_context.dart';
import '../widgets/star_row.dart';
import '../widgets/sticker_view.dart';

/// Stickers for stars. There is no real money anywhere in the app.
class StickerShopPage extends StatelessWidget {
  const StickerShopPage({super.key});

  Future<void> _buy(BuildContext context, Sticker sticker) async {
    final family = context.readFamily();
    final player = family.player;
    if (player == null) return;
    if (family.stars < sticker.price) {
      context.toast('${sticker.price - family.stars} more stars needed');
      return;
    }
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(sticker.name, textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StickerView(sticker.id, size: 110),
            const SizedBox(height: 16),
            _Price(sticker.price, size: 30),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          IconButton.outlined(
            tooltip: 'No',
            iconSize: 34,
            onPressed: () => context.pop(false),
            icon: const Icon(Icons.close_rounded),
          ),
          const SizedBox(width: 20),
          IconButton.filled(
            tooltip: 'Yes',
            iconSize: 34,
            style: IconButton.styleFrom(backgroundColor: Play.green),
            onPressed: () => context.pop(true),
            icon: const Icon(Icons.check_rounded, color: Colors.white),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    context.buzz(strong: true);
    context.read<CollectionCubit<OwnedSticker>>().add(
      OwnedSticker(id: newId(), playerId: player.id, stickerId: sticker.id),
    );
    context.toast('${sticker.name} is in your box');
  }

  @override
  Widget build(BuildContext context) {
    final family = context.watchFamily();
    final owned = {for (final s in family.myStickers) s.stickerId};
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sticker shop'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: StarPurse(family.stars),
          ),
        ],
      ),
      body: GridView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 140,
          mainAxisExtent: 140,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        children: [
          for (final s in stickers)
            Opacity(
              opacity: owned.contains(s.id) || family.stars >= s.price
                  ? 1
                  : 0.45,
              child: AppCard(
                padding: const EdgeInsets.all(10),
                color: Color.alphaBlend(
                  Play.purple.withValues(alpha: 0.10),
                  context.colors.surfaceContainerLow,
                ),
                onTap: owned.contains(s.id) ? null : () => _buy(context, s),
                child: Semantics(
                  label: s.name,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      StickerView(s.id, size: 66),
                      const SizedBox(height: 10),
                      if (owned.contains(s.id))
                        const Icon(
                          Icons.check_circle_rounded,
                          color: Play.green,
                          size: 26,
                        )
                      else
                        _Price(s.price, size: 22),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Price extends StatelessWidget {
  const _Price(this.price, {required this.size});

  final int price;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.star_rounded, color: Play.star, size: size + 4),
      const SizedBox(width: 3),
      Text('$price', style: context.text.titleLarge?.copyWith(fontSize: size)),
    ],
  );
}
