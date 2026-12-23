import 'package:pollster/core/core.dart';

import '../../domain/poll.dart';
import '../../domain/tally.dart';

/// How each age band split its votes.
class AgeBreakdown extends StatelessWidget {
  const AgeBreakdown({super.key, required this.poll});

  final Poll poll;

  static Color colorOf(Poll poll, int index) {
    final hsl = HSLColor.fromColor(poll.category.color);
    return hsl
        .withLightness((0.34 + index * 0.15).clamp(0.0, 0.88))
        .withSaturation((hsl.saturation - index * 0.08).clamp(0.2, 1.0))
        .toColor();
  }

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final band in AgeBand.values)
          _BandRow(poll: poll, band: band, votes: poll.votesInBand(band)),
        const SizedBox(height: Gap.sm),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            for (final (i, option) in poll.options.indexed)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: colorOf(poll, i),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      option.label,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    ),
  );
}

class _BandRow extends StatelessWidget {
  const _BandRow({required this.poll, required this.band, required this.votes});

  final Poll poll;
  final AgeBand band;
  final List<int> votes;

  @override
  Widget build(BuildContext context) {
    final total = votes.fold(0, (sum, n) => sum + n);
    final best = votes.fold(0, (a, b) => a > b ? a : b);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${band.label}${poll.myAge == band ? ' (you)' : ''}',
                  style: context.text.labelLarge,
                ),
              ),
              Text(
                total == 0
                    ? 'No votes'
                    : '${poll.options[votes.indexOf(best)].label} ${Fmt.percent(best / total)}',
                style: context.text.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 12,
              child: total == 0
                  ? ColoredBox(
                      color: context.colors.outlineVariant,
                      child: const SizedBox.expand(),
                    )
                  : Row(
                      spacing: 2,
                      children: [
                        for (final (i, n) in votes.indexed)
                          if (n > 0)
                            Expanded(
                              flex: n,
                              child: ColoredBox(
                                color: AgeBreakdown.colorOf(poll, i),
                                child: const SizedBox.expand(),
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
}
