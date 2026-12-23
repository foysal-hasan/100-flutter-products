import 'package:parcelo/core/core.dart';

import '../../domain/carrier.dart';
import '../../domain/town.dart';
import 'common.dart';
import 'route_map.dart';
import 'route_strip.dart';

/// A parcel card on top of its route, used in onboarding.
class JourneyArt extends StatelessWidget {
  const JourneyArt({super.key});

  @override
  Widget build(BuildContext context) => FittedBox(
    child: SizedBox(
      width: 330,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RouteMap(
            from: townNamed('Port Alder'),
            to: townNamed('Coldwater'),
            progress: 0.68,
            color: Color(Carrier.swiftline.colorValue),
            height: 220,
          ),
          Transform.translate(
            offset: const Offset(0, -26),
            child: const _ArtCard(),
          ),
        ],
      ),
    ),
  );
}

/// The parcel card alone, for the sign-in page.
class CardArt extends StatelessWidget {
  const CardArt({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: SizedBox(width: 300, child: _ArtCard()));
}

class _ArtCard extends StatelessWidget {
  const _ArtCard();

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 18),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [
        BoxShadow(
          color: Color(0x26000000),
          blurRadius: 22,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const CarrierMark(Carrier.swiftline),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Walnut desk lamp', style: context.text.titleMedium),
                  Text(
                    'By 18:00 today',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        RouteStrip(progress: 0.82, color: readable(context, amberInk)),
      ],
    ),
  );
}
