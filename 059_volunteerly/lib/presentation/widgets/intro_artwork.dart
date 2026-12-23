import 'package:volunteerly/core/core.dart';

import '../../domain/opportunity.dart';
import 'impact_tree.dart';

/// The impact tree over a deep green field.
class TreeArtwork extends StatelessWidget {
  const TreeArtwork({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF15803D), Color(0xFF166534)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (!compact) ...[
              const Spacer(),
              Text(
                '64',
                style: context.text.displayLarge?.copyWith(color: Colors.white),
              ),
              const Text(
                'hours given, one leaf each',
                style: TextStyle(color: Colors.white),
              ),
              const Spacer(),
            ],
            ImpactTree(
              hours: 64,
              height: constraints.maxHeight * (compact ? 0.94 : 0.62),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A week with free slots filled by suitable shifts.
class WeekArtwork extends StatelessWidget {
  const WeekArtwork({super.key});

  static const _rows = [
    ('Thu', 'Serve supper', '17:00', Cause.food, 96),
    ('Sat', 'Plant a hedge', '9:00', Cause.nature, 100),
    ('Sat', 'Phone help', '14:00', Cause.elders, 72),
    ('Sun', 'Walk dogs', '8:00', Cause.animals, 65),
  ];

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(28),
    child: ColoredBox(
      color: context.colors.tertiary.withValues(alpha: 0.18),
      child: FittedBox(
        child: SizedBox(
          width: 342,
          height: 520,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 14,
              children: [
                for (final (day, title, time, cause, score) in _rows)
                  AppCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 42,
                          child: Text(day, style: context.text.titleMedium),
                        ),
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: cause.color,
                          child: Icon(
                            cause.icon,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: context.text.titleSmall),
                              Text(time, style: context.text.bodySmall),
                            ],
                          ),
                        ),
                        Text(
                          '$score%',
                          style: context.text.titleMedium?.copyWith(
                            color: context.colors.primary,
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
