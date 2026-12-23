import 'package:satoshi_view/core/core.dart';

import '../../domain/coin.dart';
import '../../domain/currency.dart';
import '../portfolio_context.dart';

Color trendColor(BuildContext context, double change) => change < 0
    ? Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFFF7A6B)
          : const Color(0xFFCB3A31)
    : Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF45CB91)
    : const Color(0xFF14824F);

String signedPercent(double ratio) =>
    '${ratio < 0 ? '' : '+'}${Fmt.percent(ratio, decimals: 2)}';

/// Money the user owns. Masked when values are hidden.
class PrivateMoney extends StatelessWidget {
  const PrivateMoney(this.usd, {super.key, this.style, this.signed = false});

  final double usd;
  final TextStyle? style;

  /// Adds a plus or minus and the matching colour.
  final bool signed;

  @override
  Widget build(BuildContext context) {
    final money = context.watchMarket().money;
    final isHidden = context.watchPreferences().hideValues;
    return Text(
      isHidden
          ? '••••'
          : signed
          ? money.signed(usd)
          : money.value(usd),
      maxLines: 1,
      style: signed && !isHidden
          ? (style ?? context.text.bodySmall)?.copyWith(
              color: trendColor(context, usd),
            )
          : style,
    );
  }
}

class Muted extends StatelessWidget {
  const Muted(this.text, {super.key, this.maxLines = 1, this.align});

  final String text;
  final int maxLines;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: maxLines,
    textAlign: align,
    overflow: TextOverflow.ellipsis,
    style: context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}

/// Coin disc with a bevel and the initial of the symbol.
class CoinBadge extends StatelessWidget {
  const CoinBadge(this.coin, {super.key, this.size = 42});

  final Coin? coin;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(coin?.color ?? 0xFF7D8590);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(color, Colors.white, 0.28)!, color],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.35),
          width: size * 0.05,
        ),
      ),
      child: coin?.id == 'BTC'
          ? Icon(
              Icons.currency_bitcoin_rounded,
              color: Colors.white,
              size: size * 0.6,
            )
          : Text(
              coin?.id.substring(0, 1) ?? '?',
              style: TextStyle(
                color: Colors.white,
                fontSize: size * 0.42,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
  }
}

/// Tappable form row that shows a value and opens a picker.
class PickerRow extends StatelessWidget {
  const PickerRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.leading,
  });

  final String label;
  final String value;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: Gap.md)],
        Text(
          label,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: Gap.md),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
        ),
        if (onTap != null) const Icon(Icons.expand_more_rounded, size: 20),
      ],
    ),
  );
}

/// Label and value inside a card.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.color, this.onTap});

  final String label;
  final String value;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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

class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(children: rows),
    ),
  );
}

/// Bottom sheet list of options. Pops the chosen value.
Future<T?> pickOption<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required T? selected,
  required String Function(T value) labelOf,
  String Function(T value)? detailOf,
  Widget Function(T value)? leadingOf,
}) => context.sheet<T>(
  (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: context.text.titleLarge),
      const SizedBox(height: Gap.sm),
      for (final v in values)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: leadingOf?.call(v),
          title: Text(labelOf(v)),
          subtitle: detailOf == null ? null : Text(detailOf(v)),
          trailing: v == selected
              ? Icon(Icons.check_rounded, color: context.colors.primary)
              : null,
          onTap: () => context.pop(v),
        ),
    ],
  ),
);

/// Amount with its symbol, for example `0.184 BTC`.
String coinAmount(double amount, String symbol) =>
    '${formatAmount(amount)} $symbol';
