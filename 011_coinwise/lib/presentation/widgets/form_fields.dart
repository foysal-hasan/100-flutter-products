import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/money.dart';
import '../../domain/wallet.dart';
import '../books_context.dart';

/// Large amount input. Read the value with [parse].
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    this.label = 'Amount',
    this.min = 0.01,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final double min;
  final bool autofocus;

  static double parse(String text) =>
      cents(double.parse(text.trim().replaceAll(',', '')));

  /// Text for an existing amount.
  static String textOf(double? value) => value?.toStringAsFixed(2) ?? '';

  @override
  Widget build(BuildContext context) => TextFormField(
    key: const ValueKey('amount'),
    controller: controller,
    autofocus: autofocus,
    keyboardType: const TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    ),
    style: context.text.headlineMedium,
    decoration: InputDecoration(
      labelText: label,
      prefixText: '${context.watchPreferences().currency.symbol} ',
    ),
    validator: Validators.number(min: min, max: 1000000),
  );
}

/// Tappable form row that shows a value and opens a picker.
class PickerRow extends StatelessWidget {
  const PickerRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
    child: Row(
      children: [
        Icon(icon, size: 20, color: context.colors.onSurfaceVariant),
        const SizedBox(width: Gap.md),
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
        const Icon(Icons.expand_more_rounded, size: 20),
      ],
    ),
  );
}

extension WalletStyle on Wallet {
  IconData get iconData => switch (type) {
    WalletType.checking => Icons.account_balance_outlined,
    WalletType.savings => Icons.savings_outlined,
    WalletType.credit => Icons.credit_card_rounded,
    WalletType.cash => Icons.payments_outlined,
  };
}

/// Asks for one of the active accounts. Returns its id.
Future<String?> pickWallet(
  BuildContext context,
  Books books, {
  String? selectedId,
}) => context.sheet<String>(
  (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Choose an account', style: context.text.titleLarge),
      const SizedBox(height: Gap.sm),
      for (final w in books.activeWallets)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(w.iconData),
          title: Text(w.name),
          subtitle: Text(context.watchPreferences().money(books.balance(w))),
          trailing: w.id == selectedId
              ? Icon(Icons.check_rounded, color: context.colors.primary)
              : null,
          onTap: () => context.pop(w.id),
        ),
    ],
  ),
);

/// Keeps the time of day of [current] when only the date changes.
Future<DateTime?> pickDay(
  BuildContext context,
  DateTime current, {
  DateTime? last,
}) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: current,
    firstDate: DateTime(2015),
    lastDate: last ?? DateTime.now(),
  );
  return picked == null
      ? null
      : DateTime(
          picked.year,
          picked.month,
          picked.day,
          current.hour,
          current.minute,
        );
}
