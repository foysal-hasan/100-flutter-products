import 'package:gadgetry/core/core.dart';

import '../../domain/gadget.dart';
import '../pages/gadget_page.dart';
import 'device_art.dart';
import 'store_widgets.dart';

/// Store entry with picture, match score and price.
class GadgetTile extends StatelessWidget {
  const GadgetTile(this.gadget, {super.key, required this.match});

  final Gadget gadget;
  final int? match;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    onTap: () => context.push<void>(GadgetPage(gadgetId: gadget.id)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 118,
          child: Stack(
            fit: StackFit.expand,
            children: [
              DeviceStage.of(gadget, padding: 8, radius: 0),
              if (match != null && !gadget.isAccessory)
                Positioned(left: 10, top: 10, child: _MatchBadge(match!)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      gadget.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      gadget.summary,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (gadget.stock == 0)
                      Text('Out of stock', style: context.text.titleSmall)
                    else
                      PriceLabel(gadget),
                  ],
                ),
              ),
              if (!gadget.isAccessory) CompareButton(gadget: gadget),
            ],
          ),
        ),
      ],
    ),
  );
}

class _MatchBadge extends StatelessWidget {
  const _MatchBadge(this.score);

  final int score;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: context.colors.onSurface,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      '$score% match',
      style: context.text.labelSmall?.copyWith(
        color: context.colors.surface,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
