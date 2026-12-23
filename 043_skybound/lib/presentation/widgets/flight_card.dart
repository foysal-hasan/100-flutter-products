import 'package:skybound/core/core.dart';

import '../../domain/flight.dart';
import 'route_line.dart';

/// Two-letter airline mark in a stable colour.
class AirlineMark extends StatelessWidget {
  const AirlineMark(this.flight, {super.key, this.size = 34});

  final Flight flight;
  final double size;

  @override
  Widget build(BuildContext context) {
    final code = flight.number.split(' ').first;
    final color = switch (code) {
      'MD' => const Color(0xFF1E40AF),
      'CW' => const Color(0xFFE0567A),
      'NL' => const Color(0xFF0E7490),
      _ => const Color(0xFFB45309),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Text(
        code,
        style: context.text.labelLarge?.copyWith(
          color: Colors.white,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

class FlightCard extends StatelessWidget {
  const FlightCard({
    super.key,
    required this.flight,
    required this.price,
    required this.onTap,
    this.badge,
  });

  final Flight flight;
  final String price;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AppCard(
      onTap: onTap,
      child: Column(
        children: [
          RouteLine(flight),
          const Divider(height: 26),
          Row(
            children: [
              AirlineMark(flight),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      flight.airline,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      flight.number,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (badge != null) ...[
                Pill(badge!, color: const Color(0xFF16A34A)),
                const SizedBox(width: 10),
              ],
              Text(
                price,
                style: context.text.titleLarge?.copyWith(
                  color: context.colors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
