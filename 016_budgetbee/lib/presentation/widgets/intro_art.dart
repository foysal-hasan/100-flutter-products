import 'package:budgetbee/core/core.dart';

import 'envelope_visuals.dart';

/// Three envelopes on a honeycomb, used by onboarding and sign-in.
class EnvelopeArt extends StatelessWidget {
  const EnvelopeArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: honey,
      child: CustomPaint(
        painter: const CombPainter(opacity: 0.28),
        child: Center(
          child: FittedBox(
            child: SizedBox(
              width: 300,
              height: 250,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  for (final (x, y, turn, color, icon, label, fill) in const [
                    (
                      -0.95,
                      -0.35,
                      -0.09,
                      0xFF1C7ED6,
                      Icons.flight_rounded,
                      'Spring trip',
                      0.55,
                    ),
                    (
                      0.95,
                      -0.55,
                      0.08,
                      0xFFD6336C,
                      Icons.celebration_rounded,
                      'Fun',
                      0.35,
                    ),
                    (
                      0.0,
                      0.8,
                      -0.02,
                      0xFF2F9E44,
                      Icons.shopping_basket_rounded,
                      'Groceries',
                      0.72,
                    ),
                  ])
                    Align(
                      alignment: Alignment(x, y),
                      child: Transform.rotate(
                        angle: turn,
                        child: _MiniEnvelope(
                          color: Color(color),
                          icon: icon,
                          label: label,
                          fill: fill,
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
  );
}

class _MiniEnvelope extends StatelessWidget {
  const _MiniEnvelope({
    required this.color,
    required this.icon,
    required this.label,
    required this.fill,
  });

  final Color color;
  final IconData icon;
  final String label;
  final double fill;

  @override
  Widget build(BuildContext context) => Container(
    width: 150,
    height: 118,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 50,
          child: CustomPaint(
            painter: FlapPainter(color),
            child: Align(
              alignment: const Alignment(0, -0.4),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Text(label, style: context.text.titleSmall?.copyWith(color: ink)),
              LinearProgressIndicator(
                value: fill,
                minHeight: 7,
                borderRadius: BorderRadius.circular(7),
                color: color,
                backgroundColor: color.withValues(alpha: 0.16),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Money flowing from the pool into envelopes.
class AssignArt extends StatelessWidget {
  const AssignArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: ink,
      child: Center(
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              spacing: 12,
              children: [
                Container(
                  width: 270,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: honey,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ready to assign',
                        style: context.text.titleSmall?.copyWith(color: ink),
                      ),
                      Text(
                        r'$1,480',
                        style: context.text.displaySmall?.copyWith(color: ink),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_downward_rounded, color: honey),
                for (final (color, icon, label, amount) in const [
                  (0xFF9775FA, Icons.cottage_rounded, 'Rent', r'$1,250'),
                  (
                    0xFF51CF66,
                    Icons.shopping_basket_rounded,
                    'Groceries',
                    r'$160',
                  ),
                  (0xFF66D9E8, Icons.umbrella_rounded, 'Rainy day', r'$70'),
                ])
                  Container(
                    width: 270,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B3320),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      spacing: 12,
                      children: [
                        Icon(icon, color: Color(color)),
                        Expanded(
                          child: Text(
                            label,
                            style: context.text.titleSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Text(
                          amount,
                          style: context.text.titleSmall?.copyWith(
                            color: Colors.white,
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
