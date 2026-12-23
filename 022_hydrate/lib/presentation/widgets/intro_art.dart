import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import 'beverage_style.dart';
import 'water_vessel.dart';

/// The home vessel at three quarters, used on the first onboarding slide.
class VesselArt extends StatelessWidget {
  const VesselArt({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    child: WaterVessel(
      level: 0.68,
      pace: 0.55,
      child: Text('1.50 L', style: context.text.displayMedium),
    ),
  );
}

/// Floating drink badges with what each one counts for.
class DrinksArt extends StatelessWidget {
  const DrinksArt({super.key});

  static const _drinks = [
    (
      Beverage(
        id: '1',
        name: 'Water',
        factor: 1,
        icon: 'water',
        color: 0xFF0EA5E9,
      ),
      -1.0,
      -1.0,
    ),
    (
      Beverage(
        id: '2',
        name: 'Coffee',
        factor: 0.9,
        icon: 'coffee',
        color: 0xFF78533A,
      ),
      1.0,
      -0.6,
    ),
    (
      Beverage(
        id: '3',
        name: 'Tea',
        factor: 0.95,
        icon: 'tea',
        color: 0xFF65A30D,
      ),
      -1.0,
      0.6,
    ),
    (
      Beverage(
        id: '4',
        name: 'Juice',
        factor: 0.85,
        icon: 'glass',
        color: 0xFFF59E0B,
      ),
      1.0,
      1.0,
    ),
  ];

  @override
  Widget build(BuildContext context) => _Panel(
    child: SizedBox(
      width: 270,
      height: 380,
      child: Stack(
        children: [
          for (final (drink, x, y) in _drinks)
            Align(
              alignment: Alignment(x, y),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BeverageBadge(drink, size: 92),
                  const SizedBox(height: 6),
                  Text(
                    Fmt.percent(drink.factor),
                    style: context.text.titleMedium,
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(28),
    ),
    child: Center(
      child: FittedBox(
        child: Padding(padding: const EdgeInsets.all(28), child: child),
      ),
    ),
  );
}
