import 'package:vaultbank/core/core.dart';

import '../bank_context.dart';
import '../cubits/preferences_cubit.dart';

class BankSettingsPage extends StatelessWidget {
  const BankSettingsPage({super.key});

  Future<T?> _pick<T>(
    BuildContext context, {
    required String title,
    required List<T> values,
    required T? selected,
    required String Function(T value) labelOf,
  }) => context.sheet<T>(
    (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.text.titleLarge),
        const SizedBox(height: Gap.sm),
        for (final v in values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(labelOf(v)),
            trailing: v == selected
                ? Icon(Icons.check_rounded, color: context.colors.primary)
                : null,
            onTap: () => context.pop(v),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PreferencesCubit>();
    final prefs = context.watchPreferences();
    final bank = context.watchBank();
    final account =
        bank.account(prefs.defaultAccountId) ?? bank.accounts.firstOrNull;
    String money(double v) => Fmt.money(v, decimals: 0);
    return SettingsPage(
      appName: 'VaultBank',
      sections: [
        SettingsSection(
          title: 'Payments',
          children: [
            ListTile(
              leading: const Icon(Icons.speed_rounded),
              title: const Text('Daily payment limit'),
              subtitle: const Text('Payments to other people'),
              trailing: Text(
                money(prefs.dailyLimit),
                style: context.text.labelLarge,
              ),
              onTap: () async {
                final value = await _pick<double>(
                  context,
                  title: 'Daily payment limit',
                  values: const [250, 500, 1000, 2500, 5000],
                  selected: prefs.dailyLimit,
                  labelOf: money,
                );
                if (value != null) cubit.set(dailyLimit: value);
              },
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_outlined),
              title: const Text('Pay from'),
              subtitle: Text(account?.name ?? 'No account'),
              onTap: () async {
                final value = await _pick<String>(
                  context,
                  title: 'Pay from',
                  values: [for (final a in bank.accounts) a.id],
                  selected: account?.id,
                  labelOf: (id) => bank.account(id)?.name ?? '',
                );
                if (value != null) cubit.set(defaultAccountId: value);
              },
            ),
          ],
        ),
        SettingsSection(
          title: 'Privacy and alerts',
          children: [
            SwitchListTile(
              secondary: const Icon(Icons.visibility_off_outlined),
              title: const Text('Hide balances'),
              subtitle: const Text('Useful on the train'),
              value: prefs.hideBalances,
              onChanged: (value) => cubit.set(hideBalances: value),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_none_rounded),
              title: const Text('Large payment alert'),
              subtitle: Text('From ${money(prefs.largePayment)}'),
              onTap: () async {
                final value = await _pick<double>(
                  context,
                  title: 'Alert me from',
                  values: const [50, 100, 300, 500, 1000],
                  selected: prefs.largePayment,
                  labelOf: money,
                );
                if (value != null) cubit.set(largePayment: value);
              },
            ),
          ],
        ),
      ],
      privacy: const [
        'VaultBank is a demo. No real account, card or payment is involved.',
        'Everything you enter stays on this device in demo mode.',
        'Card numbers are hidden until you ask to see them.',
        'Limits and alert settings are stored on this device only.',
      ],
    );
  }
}
