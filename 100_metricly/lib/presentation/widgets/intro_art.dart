import 'package:metricly/core/core.dart';

import '../../domain/metric.dart';
import '../board.dart';
import 'metric_widgets.dart';
import 'trend_painter.dart';

/// Dashboard card with a trend, for onboarding and sign-in.
class TrendArt extends StatelessWidget {
  const TrendArt({super.key, this.compact = false});

  final bool compact;

  static const _values = <double>[
    31,
    34,
    33,
    38,
    41,
    47,
    45,
    39,
    42,
    44,
    40,
    46,
    53,
    51,
    47,
    49,
    22,
    48,
    52,
    60,
    58,
    54,
    57,
    61,
    59,
    66,
    74,
    71,
  ];

  @override
  Widget build(BuildContext context) => _Backdrop(
    child: Column(
      spacing: 12,
      children: [
        _Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Revenue', style: context.text.bodySmall),
              Row(
                spacing: 8,
                children: [
                  Text(r'$148,210', style: context.text.headlineSmall),
                  const Delta(Metric.revenue, 0.084),
                ],
              ),
              const SizedBox(height: 10),
              Spark(
                _values,
                color: context.colors.primary,
                height: compact ? 60 : 96,
              ),
            ],
          ),
        ),
        if (!compact)
          _Tile(
            child: Row(
              spacing: 12,
              children: [
                Icon(Icons.trending_down_rounded, color: context.colors.error),
                Expanded(
                  child: Text(
                    'Conversion -57% on Sunday. Card payments were down.',
                    style: context.text.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Goal bar and channel bars.
class GoalArt extends StatelessWidget {
  const GoalArt({super.key});

  @override
  Widget build(BuildContext context) => _Backdrop(
    child: Column(
      spacing: 12,
      children: [
        _Tile(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'New customers',
                      style: context.text.titleMedium,
                    ),
                  ),
                  const Pill('On track', color: Color(0xFF16A34A)),
                ],
              ),
              LinearProgressIndicator(
                value: 0.72,
                minHeight: 10,
                borderRadius: BorderRadius.circular(5),
              ),
              Text('972 of 1,350 this month', style: context.text.bodySmall),
            ],
          ),
        ),
        _Tile(
          child: Column(
            spacing: 9,
            children: [
              for (final (channel, value) in const [
                (Channel.organic, 0.94),
                (Channel.paid, 0.58),
                (Channel.referral, 0.3),
                (Channel.email, 0.42),
              ])
                Row(
                  children: [
                    SizedBox(
                      width: 74,
                      child: Text(
                        channel.label,
                        style: context.text.labelMedium,
                      ),
                    ),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: 9,
                        borderRadius: BorderRadius.circular(4),
                        color: channelColor(context, channel),
                        backgroundColor: context.colors.outlineVariant,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: ColoredBox(
      color: context.colors.primary.withValues(alpha: 0.13),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: SizedBox(width: 296, child: child),
        ),
      ),
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1A000000),
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: child,
  );
}
