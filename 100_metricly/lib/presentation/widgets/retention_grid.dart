import 'package:metricly/core/core.dart';

import '../../domain/insight.dart';

/// Cohort heatmap in one hue; a stronger tint is a higher share.
class RetentionGrid extends StatefulWidget {
  const RetentionGrid(this.cohorts, {super.key});

  final List<Cohort> cohorts;

  @override
  State<RetentionGrid> createState() => _RetentionGridState();
}

class _RetentionGridState extends State<RetentionGrid> {
  (Cohort, int)? _selected;

  static const _strongest = 0.42;

  @override
  Widget build(BuildContext context) {
    final columns = widget.cohorts.fold(
      0,
      (max, c) => c.active.length > max ? c.active.length : max,
    );
    final muted = context.text.labelSmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final selected = _selected;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 24,
          child: Text(
            selected == null
                ? 'Months after the first order'
                : '${Fmt.pattern('MMMM', selected.$1.month)}: '
                      '${Fmt.number(selected.$1.active[selected.$2])} of '
                      '${Fmt.number(selected.$1.size)} ordered '
                      '${selected.$2 == 1 ? 'a month' : '${selected.$2} months'} '
                      'later',
            style: context.text.labelLarge,
          ),
        ),
        Row(
          children: [
            const SizedBox(width: 38),
            for (var m = 1; m < columns; m++)
              Expanded(
                child: Text('$m', textAlign: TextAlign.center, style: muted),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (final c in widget.cohorts)
          if (c.active.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  SizedBox(
                    width: 38,
                    child: Text(Fmt.pattern('MMM', c.month), style: muted),
                  ),
                  for (var m = 1; m < columns; m++)
                    Expanded(
                      child: m >= c.active.length
                          ? const SizedBox(height: 36)
                          : _Cell(
                              share: c.retention(m),
                              strength: (c.retention(m) / _strongest).clamp(
                                0.08,
                                1.0,
                              ),
                              selected: selected == (c, m),
                              onTap: () => setState(
                                () => _selected = selected == (c, m)
                                    ? null
                                    : (c, m),
                              ),
                            ),
                    ),
                ],
              ),
            ),
      ],
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.share,
    required this.strength,
    required this.selected,
    required this.onTap,
  });

  final double share;
  final double strength;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 36,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          context.colors.primary.withValues(alpha: strength),
          context.colors.surface,
        ),
        borderRadius: BorderRadius.circular(5),
        border: selected
            ? Border.all(color: context.colors.onSurface, width: 2)
            : null,
      ),
      child: Text(
        '${(share * 100).round()}',
        style: context.text.labelSmall?.copyWith(
          color: strength > 0.55
              ? context.colors.onPrimary
              : context.colors.onSurface,
        ),
      ),
    ),
  );
}
