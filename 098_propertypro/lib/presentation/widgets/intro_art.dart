import 'package:propertypro/core/core.dart';

import '../../domain/property.dart';
import 'area_map.dart';
import 'facade_painter.dart';

/// Street view with a floating price card.
class StreetArt extends StatelessWidget {
  const StreetArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Stack(
      fit: StackFit.expand,
      children: [
        const CustomPaint(
          painter: FacadePainter(PropertyType.house, 7, large: true),
        ),
        Positioned(
          left: 16,
          top: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  r'$865,000',
                  style: context.text.titleLarge?.copyWith(
                    color: const Color(0xFF111827),
                  ),
                ),
                Text(
                  r'$34,000 cheaper this week',
                  style: context.text.labelMedium?.copyWith(
                    color: const Color(0xFF15803D),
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

/// City map with a few price pins.
class MapArt extends StatelessWidget {
  const MapArt({super.key});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(24),
    child: Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: MapPainter(
            dark: Theme.of(context).brightness == Brightness.dark,
            label: context.text.labelLarge!,
          ),
        ),
        for (final (x, y, text, hot) in const [
          (-0.55, -0.6, r'$729K', false),
          (0.15, -0.15, r'$569K', true),
          (-0.4, 0.35, r'$412K', false),
          (0.6, 0.55, r'$540K', false),
        ])
          Align(
            alignment: Alignment(x, y),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: hot ? context.colors.tertiary : context.colors.primary,
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                text,
                style: context.text.titleSmall?.copyWith(
                  color: hot
                      ? context.colors.onTertiary
                      : context.colors.onPrimary,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
