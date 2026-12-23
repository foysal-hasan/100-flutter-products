import 'package:propertypro/core/core.dart';

import '../../domain/finance.dart';
import '../../domain/property.dart';

/// Label and amount on one line.
class AmountRow extends StatelessWidget {
  const AmountRow(
    this.label,
    this.value, {
    super.key,
    this.color,
    this.strong = false,
  });

  final String label;
  final String value;

  /// Colour of the matching chart segment.
  final Color? color;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? context.text.titleMedium : context.text.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        spacing: 10,
        children: [
          if (color != null)
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}

/// Monthly cost ring with a line per part.
class MonthlyCostCard extends StatelessWidget {
  const MonthlyCostCard(this.cost, {super.key});

  final MonthlyCost cost;

  static const _colors = [
    Color(0xFF3B63D8),
    Color(0xFFF59E0B),
    Color(0xFF14A38B),
    Color(0xFF9333EA),
  ];

  @override
  Widget build(BuildContext context) {
    final parts = [
      ('Loan repayment', cost.repayment),
      ('Property tax', cost.tax),
      ('Insurance', cost.insurance),
      if (cost.fee > 0) ('Building fee', cost.fee.toDouble()),
    ];
    return AppCard(
      child: Column(
        spacing: Gap.md,
        children: [
          DonutChart(
            size: 148,
            thickness: 16,
            points: [
              for (final (i, (label, value)) in parts.indexed)
                ChartPoint(label, value, color: _colors[i]),
            ],
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(dollars(cost.total), style: context.text.titleLarge),
                Text('a month', style: context.text.bodySmall),
              ],
            ),
          ),
          Column(
            children: [
              for (final (i, (label, value)) in parts.indexed)
                AmountRow(label, dollars(value), color: _colors[i]),
            ],
          ),
        ],
      ),
    );
  }
}

/// Titled slider with a live value.
class ValueSlider extends StatelessWidget {
  const ValueSlider({
    super.key,
    required this.label,
    required this.value,
    required this.text,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final double value;
  final String text;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(child: Text(label, style: context.text.bodyMedium)),
          Text(text, style: context.text.titleSmall),
        ],
      ),
      Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        label: text,
        onChanged: onChanged,
      ),
    ],
  );
}

/// Dated steps of an offer, viewing or listing, newest first.
class EventLog extends StatelessWidget {
  const EventLog(this.events, {super.key, this.myName = ''});

  final List<ListingEvent> events;

  /// Replaces the stored placeholder `You`.
  final String myName;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final e in events.reversed)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Avatar(
                e.actor == 'You' && myName.isNotEmpty ? myName : e.actor,
                size: 30,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${e.actor} ${e.text}',
                      style: context.text.bodyMedium,
                    ),
                    Text(
                      '${Fmt.dayMonth(e.at)}, ${Fmt.time(e.at)}',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
