import 'package:fleetview/core/core.dart';

import '../../domain/geo.dart';
import 'district_painter.dart';

/// District map with a route in progress and a trip card.
class RouteArt extends StatelessWidget {
  const RouteArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: DistrictPainter(
            dark: Theme.of(context).brightness == Brightness.dark,
            label: context.text.labelSmall!,
            accent: context.colors.primary,
            path: route(place('depot'), place('port')),
            progress: 0.62,
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: context.colors.outlineVariant),
            ),
            child: Row(
              spacing: 12,
              children: [
                Icon(
                  Icons.local_shipping_rounded,
                  color: context.colors.primary,
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Text(
                        'Hauler 01 to Eastgate port',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleSmall,
                      ),
                      LinearProgressIndicator(
                        value: 0.62,
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Failed safety check turning into a work order.
class CheckArt extends StatelessWidget {
  const CheckArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: ColoredBox(
      color: context.colors.primary.withValues(alpha: 0.12),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 290,
            child: Column(
              spacing: 10,
              children: [
                for (final (label, good) in const [
                  ('Brakes and handbrake', true),
                  ('Lights and indicators', true),
                  ('Tyres and wheel nuts', false),
                ])
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(label, style: context.text.titleSmall),
                        ),
                        Icon(
                          good
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: good
                              ? const Color(0xFF22A355)
                              : const Color(0xFFE5484D),
                        ),
                      ],
                    ),
                  ),
                Icon(
                  Icons.arrow_downward_rounded,
                  color: context.colors.primary,
                ),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: context.colors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    spacing: 10,
                    children: [
                      Icon(
                        Icons.build_rounded,
                        color: context.colors.onPrimary,
                      ),
                      Expanded(
                        child: Text(
                          'Order 515 opened',
                          style: context.text.titleSmall?.copyWith(
                            color: context.colors.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
