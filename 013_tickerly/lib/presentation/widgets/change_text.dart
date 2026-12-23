import 'package:tickerly/core/core.dart';

Color changeColor(BuildContext context, double change) => change < 0
    ? Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFFF6B63)
          : const Color(0xFFD13B33)
    : context.colors.primary;

String signedMoney(double value) =>
    '${value < 0 ? '-' : '+'}${Fmt.money(value.abs())}';

String signedPercent(double ratio) =>
    '${ratio < 0 ? '' : '+'}${Fmt.percent(ratio, decimals: 2)}';

class ChangeText extends StatelessWidget {
  const ChangeText(this.change, {super.key, this.prefix = '', this.style});

  final double change;
  final String prefix;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    '$prefix${signedPercent(change)}',
    maxLines: 1,
    style: (style ?? context.text.labelLarge)?.copyWith(
      color: changeColor(context, change),
    ),
  );
}

/// Muted caption used across the terminal-style screens.
class Caption extends StatelessWidget {
  const Caption(this.text, {super.key, this.maxLines = 1});

  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    style: context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}

/// Label and value separated by a hairline, like a data sheet.
class DataRowTile extends StatelessWidget {
  const DataRowTile(
    this.label,
    this.value, {
    super.key,
    this.color,
    this.onTap,
  });

  final String label;
  final String value;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.colors.outlineVariant),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Text(
            label,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall?.copyWith(color: color),
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_right_rounded, size: 20),
        ],
      ),
    ),
  );
}

/// Square badge with the ticker, coloured by symbol.
class TickerBadge extends StatelessWidget {
  const TickerBadge(this.symbol, {super.key, this.size = 40});

  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hue = symbol.codeUnits
        .fold<int>(0, (h, c) => (h * 37 + c) % 360)
        .toDouble();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: HSLColor.fromAHSL(
          isDark ? 0.24 : 0.16,
          hue,
          0.65,
          0.5,
        ).toColor(),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        symbol.substring(0, 2),
        style: context.text.labelLarge?.copyWith(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
          color: HSLColor.fromAHSL(1, hue, 0.6, isDark ? 0.74 : 0.34).toColor(),
        ),
      ),
    );
  }
}
