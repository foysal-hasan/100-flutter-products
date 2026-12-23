import 'package:wordsmith/core/core.dart';

import '../../domain/review.dart';

/// Letter-spaced capitals above a headline.
class Kicker extends StatelessWidget {
  const Kicker(this.label, {super.key, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    label.toUpperCase(),
    style: context.text.labelMedium?.copyWith(
      color: color ?? context.colors.primary,
      letterSpacing: 1.6,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// Section title with a rule above, like a newspaper column.
class RuledHeader extends StatelessWidget {
  const RuledHeader(this.title, {super.key, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 32, bottom: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(thickness: 1.5, color: context.colors.onSurface),
        SectionHeader(
          title,
          actionLabel: actionLabel,
          onAction: onAction,
          padding: const EdgeInsets.only(top: 10),
        ),
      ],
    ),
  );
}

/// Quotation with a coloured rule on the left.
class PullQuote extends StatelessWidget {
  const PullQuote(this.text, {super.key, this.highlight});

  final String text;

  /// Character range set in bold.
  final ({int start, int end})? highlight;

  @override
  Widget build(BuildContext context) {
    final style = context.text.bodyLarge?.copyWith(
      fontStyle: FontStyle.italic,
      height: 1.5,
    );
    return Container(
      padding: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: context.colors.primary, width: 3),
        ),
      ),
      child: Text.rich(
        TextSpan(
          children: highlight == null
              ? [TextSpan(text: text)]
              : [
                  TextSpan(text: text.substring(0, highlight!.start)),
                  TextSpan(
                    text: text.substring(highlight!.start, highlight!.end),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: context.colors.primary,
                    ),
                  ),
                  TextSpan(text: text.substring(highlight!.end)),
                ],
        ),
        style: style,
      ),
    );
  }
}

/// Three ticks that fill up as a word is learned.
class StrengthMark extends StatelessWidget {
  const StrengthMark(this.strength, {super.key, this.size = 14});

  final Strength strength;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: strength.label,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 2,
      children: [
        for (var i = 1; i <= 3; i++)
          Container(
            width: size * 0.28,
            height: size * (0.4 + i * 0.2),
            decoration: BoxDecoration(
              color: strength.index >= i
                  ? context.colors.primary
                  : context.colors.onSurface.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
      ],
    ),
  );
}
