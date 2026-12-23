import 'package:satoshi_view/core/core.dart';

import '../../domain/currency.dart';
import '../../domain/ledger.dart';
import '../cubits/preferences_cubit.dart';
import '../portfolio_context.dart';
import '../widgets/common.dart';
import 'import_page.dart';
import 'wallets_page.dart';

class SatoshiSettingsPage extends StatelessWidget {
  const SatoshiSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final cubit = context.read<PreferencesCubit>();
    return SettingsPage(
      appName: 'Satoshi View',
      sections: [
        SettingsSection(
          title: 'Portfolio',
          children: [
            ListTile(
              leading: const Icon(Icons.currency_exchange_rounded),
              title: const Text('Show values in'),
              trailing: Text(
                '${prefs.currency.code}  ${prefs.currency.symbol}',
                style: context.text.labelLarge,
              ),
              onTap: () async {
                final currency = await pickOption<DisplayCurrency>(
                  context,
                  title: 'Show values in',
                  values: DisplayCurrency.values,
                  selected: prefs.currency,
                  labelOf: (c) => '${c.code}  ${c.symbol}',
                );
                if (currency != null) cubit.set(currency: currency);
              },
            ),
            ListTile(
              leading: const Icon(Icons.layers_outlined),
              title: const Text('Cost method'),
              subtitle: Text(prefs.method.label),
              onTap: () async {
                final method = await pickOption<CostMethod>(
                  context,
                  title: 'Which coins are sold first?',
                  values: CostMethod.values,
                  selected: prefs.method,
                  labelOf: (m) => m.label,
                  detailOf: (m) => m.help,
                );
                if (method != null) cubit.set(method: method);
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.visibility_off_outlined),
              title: const Text('Hide values'),
              value: prefs.hideValues,
              onChanged: (v) => cubit.set(hideValues: v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.bolt_rounded),
              title: const Text('Moving prices'),
              value: prefs.livePrices,
              onChanged: (v) => cubit.set(livePrices: v),
            ),
          ],
        ),
        SettingsSection(
          title: 'Records',
          children: [
            ListTile(
              leading: const Icon(Icons.wallet_outlined),
              title: const Text('Wallets'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const WalletsPage()),
            ),
            ListTile(
              leading: const Icon(Icons.upload_file_outlined),
              title: const Text('Import transactions'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const ImportPage()),
            ),
          ],
        ),
      ],
      privacy: const [
        'Satoshi View only keeps records. It never asks for keys or seed '
            'phrases and cannot move coins.',
        'Transactions, wallets and plans stay on this device in demo mode.',
        'Prices are simulated and nothing here is investment or tax advice.',
        'Hide values whenever someone looks over your shoulder.',
      ],
    );
  }
}
