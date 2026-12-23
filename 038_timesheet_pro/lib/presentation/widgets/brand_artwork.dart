import 'package:timesheet_pro/core/core.dart';

/// A stylised running clock over a stack of logged hours.
class ClockArtwork extends StatelessWidget {
  const ClockArtwork({super.key, this.compact = false});

  final bool compact;

  static const _bars = [
    (Color(0xFF14B8A6), 0.82, 'Harbour website', '3h 20m'),
    (Color(0xFFFB923C), 0.64, 'Loyalty app', '2h 35m'),
    (Color(0xFFA78BFA), 0.40, 'Brand refresh', '1h 30m'),
  ];

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    padding: const EdgeInsets.all(24),
    decoration: BoxDecoration(
      color: const Color(0xFF0B3B38),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: FittedBox(
            child: Text(
              '07:25:42',
              style: context.text.displayLarge?.copyWith(
                color: Colors.white,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        SizedBox(height: compact ? 8 : 28),
        for (final (color, share, name, time) in _bars.take(compact ? 1 : 3))
          Padding(
            padding: EdgeInsets.only(bottom: compact ? 0 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        style: context.text.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    Text(
                      time,
                      style: context.text.labelLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                LinearProgressIndicator(
                  value: share,
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(5),
                  color: color,
                  backgroundColor: Colors.white12,
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
