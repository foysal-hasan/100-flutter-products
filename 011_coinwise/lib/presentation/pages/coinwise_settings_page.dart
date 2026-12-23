import 'package:coinwise/core/core.dart';

import '../books_context.dart';
import '../cubits/preferences_cubit.dart';
import 'categories_page.dart';
import 'export_page.dart';

class CoinwiseSettingsPage extends StatelessWidget {
  const CoinwiseSettingsPage({super.key});

  Future<void> _pick<T>(
    BuildContext context, {
    required String title,
    required List<T> values,
    required T selected,
    required String Function(T value) labelOf,
    required ValueChanged<T> onPicked,
  }) async {
    final picked = await context.sheet<T>(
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
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PreferencesCubit>();
    final prefs = context.watchPreferences();
    String startLabel(int day) =>
        day == 1 ? '1st of the month' : 'Day $day of the month';
    String noticeLabel(int days) =>
        days == 0 ? 'On the day' : '$days ${days == 1 ? 'day' : 'days'} before';
    return SettingsPage(
      appName: 'Coinwise',
      sections: [
        SettingsSection(
          title: 'Money',
          children: [
            ListTile(
              leading: const Icon(Icons.currency_exchange_rounded),
              title: const Text('Currency'),
              trailing: Text(
                '${prefs.currency.code}  ${prefs.currency.symbol}',
                style: context.text.labelLarge,
              ),
              onTap: () => _pick<LedgerCurrency>(
                context,
                title: 'Currency',
                values: LedgerCurrency.values,
                selected: prefs.currency,
                labelOf: (c) => '${c.code}  ${c.symbol}',
                onPicked: (c) => cubit.set(currency: c),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.date_range_outlined),
              title: const Text('Month starts on'),
              subtitle: Text(startLabel(prefs.startDay)),
              onTap: () => _pick<int>(
                context,
                title: 'Month starts on',
                values: const [1, 5, 10, 15, 20, 25, 28],
                selected: prefs.startDay,
                labelOf: startLabel,
                onPicked: (d) => cubit.set(startDay: d),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.category_outlined),
              title: const Text('Categories'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const CategoriesPage()),
            ),
            ListTile(
              leading: const Icon(Icons.table_view_outlined),
              title: const Text('Export as CSV'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const ExportPage()),
            ),
          ],
        ),
        SettingsSection(
          title: 'Alerts',
          children: [
            ListTile(
              leading: const Icon(Icons.event_outlined),
              title: const Text('Bill reminder'),
              subtitle: Text(noticeLabel(prefs.billNoticeDays)),
              onTap: () => _pick<int>(
                context,
                title: 'Bill reminder',
                values: const [0, 1, 3, 7],
                selected: prefs.billNoticeDays,
                labelOf: noticeLabel,
                onPicked: (d) => cubit.set(billNoticeDays: d),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance_wallet_outlined),
              title: const Text('Low balance'),
              subtitle: Text(
                'Below ${prefs.money(prefs.lowBalance, whole: true)}',
              ),
              onTap: () => _pick<double>(
                context,
                title: 'Warn below',
                values: const [0, 50, 100, 250, 500, 1000],
                selected: prefs.lowBalance,
                labelOf: (v) => prefs.money(v, whole: true),
                onPicked: (v) => cubit.set(lowBalance: v),
              ),
            ),
          ],
        ),
      ],
      privacy: const [
        'Coinwise never connects to your bank. You decide what gets recorded.',
        'Your entries are stored on this device in demo mode and are not '
            'shared with anyone.',
        'Preferences such as currency and reminders stay on this device.',
        'Deleting your account removes your sign-in. Reset the demo data to '
            'clear entries as well.',
      ],
    );
  }
}
