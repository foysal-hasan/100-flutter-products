import 'package:vaultbank/core/core.dart';

import '../../domain/account.dart';
import '../../domain/money.dart';
import '../bank_context.dart';

/// Large centred amount input. Read the value with [parse].
class AmountInput extends StatelessWidget {
  const AmountInput({
    super.key,
    required this.controller,
    this.label = 'Amount',
    this.min = 0.01,
    this.errorText,
  });

  final TextEditingController controller;
  final String label;
  final double min;
  final String? errorText;

  static double? parse(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', ''));
    return value == null || !value.isFinite ? null : cents(value);
  }

  @override
  Widget build(BuildContext context) => TextFormField(
    key: const ValueKey('amount'),
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    style: context.text.headlineMedium,
    decoration: InputDecoration(
      labelText: label,
      prefixText: r'$ ',
      errorText: errorText,
      errorMaxLines: 2,
    ),
    validator: Validators.number(min: min, max: 1000000),
  );
}

/// Row that names a choice and opens a picker.
class PickerRow extends StatelessWidget {
  const PickerRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.caption,
    this.leading,
  });

  final String label;
  final String value;
  final String? caption;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: Gap.md)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
            ],
          ),
        ),
        if (caption != null)
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(caption!, style: context.text.labelLarge),
          ),
        if (onTap != null) const Icon(Icons.expand_more_rounded, size: 20),
      ],
    ),
  );
}

/// Account picker row. Balances respect the privacy setting.
class AccountPicker extends StatelessWidget {
  const AccountPicker({
    super.key,
    required this.label,
    required this.accounts,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<Account> accounts;
  final Account selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => PickerRow(
    label: label,
    value: selected.name,
    caption: context.watchPreferences().balance(selected.balance),
    leading: Icon(
      Icons.account_balance_outlined,
      size: 20,
      color: context.colors.primary,
    ),
    onTap: () async {
      final id = await context.sheet<String>(
        (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Choose an account', style: context.text.titleLarge),
            const SizedBox(height: Gap.sm),
            for (final a in accounts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(a.name),
                subtitle: Text(a.masked),
                trailing: Text(
                  context.watchPreferences().balance(a.balance),
                  style: context.text.titleSmall?.copyWith(
                    color: a.id == selected.id ? context.colors.primary : null,
                  ),
                ),
                onTap: () => context.pop(a.id),
              ),
          ],
        ),
      );
      if (id != null) onSelected(id);
    },
  );
}

/// Label and value on one line, used on receipts and detail pages.
class DetailRow extends StatelessWidget {
  const DetailRow(this.label, this.value, {super.key, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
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
              style: context.text.titleSmall,
            ),
          ),
          if (onTap != null)
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: context.colors.onSurfaceVariant,
            ),
        ],
      ),
    ),
  );
}

/// Bordered list of [DetailRow]s.
class DetailCard extends StatelessWidget {
  const DetailCard({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const Divider(indent: 16),
          row,
        ],
      ],
    ),
  );
}
