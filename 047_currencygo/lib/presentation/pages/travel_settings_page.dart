import 'package:currencygo/core/core.dart';

import '../../domain/payment.dart';
import '../cubits/converter_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../travel_context.dart';
import 'compare_page.dart';
import 'currency_picker_page.dart';

class TravelSettingsPage extends StatelessWidget {
  const TravelSettingsPage({super.key});

  Future<void> _pickOption(BuildContext context, TravelSettings s) async {
    final cubit = context.read<SettingsCubit>();
    final id = await context.sheet<String>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Usual way to pay', style: context.text.titleLarge),
          const SizedBox(height: 8),
          for (final o in context.read<CollectionCubit<PaymentOption>>().items)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(optionIcon(o.kind)),
              title: Text(o.name),
              trailing: o.id == s.optionId
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => context.pop(o.id),
            ),
        ],
      ),
    );
    if (id != null) cubit.change(s.copyWith(optionId: id));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final s = cubit.state;
    final home = context.watchHome();
    final option = context.watch<CollectionCubit<PaymentOption>>().byId(
      s.optionId,
    );
    return SettingsPage(
      appName: 'CurrencyGo',
      privacy: const [
        'Trips, spends and cards stay on this device.',
        'Card entries hold only a name and fees, never numbers.',
        'No account and no tracking.',
        'You can export everything as JSON from Settings.',
      ],
      sections: [
        SettingsSection(
          title: 'Money',
          children: [
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Home currency'),
              subtitle: const Text('Totals and budgets use it'),
              trailing: Text(home.id, style: context.text.titleSmall),
              onTap: () => pickCurrency(
                context,
                title: 'Home currency',
                selected: s.home,
                onPicked: (code) {
                  cubit.change(s.copyWith(home: code));
                  context.read<ConverterCubit>().selectBase(code);
                },
              ),
            ),
            ListTile(
              leading: const Icon(Icons.credit_card_rounded),
              title: const Text('Usual way to pay'),
              subtitle: Text(option?.name ?? 'Not set'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pickOption(context, s),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.percent_rounded),
              title: const Text('Include fees when converting'),
              value: s.includeFees,
              onChanged: (v) => cubit.change(s.copyWith(includeFees: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Trip budget warning',
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 70, label: Text('70%')),
                    ButtonSegment(value: 80, label: Text('80%')),
                    ButtonSegment(value: 90, label: Text('90%')),
                  ],
                  selected: {s.budgetAlert},
                  onSelectionChanged: (v) =>
                      cubit.change(s.copyWith(budgetAlert: v.first)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
