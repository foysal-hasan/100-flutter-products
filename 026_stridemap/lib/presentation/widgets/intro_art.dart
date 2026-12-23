import 'package:stridemap/core/core.dart';

import 'route_map.dart';

/// A finished run as it appears in the app, used on the first intro slide.
class IntroRunArt extends StatelessWidget {
  const IntroRunArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const RouteMap(seed: 11, splits: [330, 318, 324, 306, 312, 298]),
        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: AppCard(
            child: Row(
              children: [
                for (final (value, label) in const [
                  ('6.2 km', 'Distance'),
                  ('32:14', 'Time'),
                  ('5:12', 'Pace'),
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          child: Text(value, style: context.text.titleLarge),
                        ),
                        Text(label, style: context.text.bodySmall),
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

/// Four weeks of growing volume, used on the plan intro slide.
class IntroPlanArt extends StatelessWidget {
  const IntroPlanArt({super.key});

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Harbour Half', style: context.text.titleLarge),
        Text('Predicted 1:52:40', style: context.text.bodyLarge),
        const SizedBox(height: 24),
        Expanded(
          child: LayoutBuilder(
            builder: (_, box) => BarChart(
              height: box.maxHeight,
              highlight: 6,
              format: (v) => '${v.round()}',
              points: const [
                ChartPoint('W1', 26),
                ChartPoint('W2', 28),
                ChartPoint('W3', 30),
                ChartPoint('W4', 23),
                ChartPoint('W5', 33),
                ChartPoint('W6', 36),
                ChartPoint('W7', 38),
                ChartPoint('W8', 18),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Slim map banner above the sign-in form.
class AuthArt extends StatelessWidget {
  const AuthArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: const RouteMap(seed: 44, splits: [330, 318, 324, 306, 312, 298]),
  );
}
