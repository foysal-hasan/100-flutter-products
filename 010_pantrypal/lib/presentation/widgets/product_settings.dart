import 'package:pantrypal/core/core.dart';

import '../cubits/preferences_cubit.dart';
import '../formatting.dart';

class PantrySettings extends StatelessWidget {
  const PantrySettings({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PreferencesCubit>();
    final preferences = context.watch<PreferencesCubit>().state;
    return SettingsPage(
      appName: 'PantryPal',
      sections: [
        SettingsSection(
          title: 'Pantry',
          children: [
            ListTile(
              title: const Text('Warn me before expiry'),
              trailing: DropdownButton<int>(
                value: preferences.soonDays,
                underline: const SizedBox.shrink(),
                onChanged: (v) => cubit.setSoonDays(v!),
                items: [
                  for (final days in PreferencesCubit.soonChoices)
                    DropdownMenuItem(value: days, child: Text('$days days')),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Draw shelves'),
              subtitle: const Text('Turn off for a plain list'),
              value: preferences.shelfView,
              onChanged: cubit.setShelfView,
            ),
          ],
        ),
        SettingsSection(
          title: 'Money',
          children: [
            ListTile(
              title: const Text('Monthly grocery budget'),
              subtitle: Text(
                preferences.budget == 0
                    ? 'Not set'
                    : context.money(preferences.budget, whole: true),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.sheet<void>((_) => const BudgetSheet()),
            ),
            ListTile(
              title: const Text('Currency'),
              trailing: DropdownButton<String>(
                value: preferences.currency,
                underline: const SizedBox.shrink(),
                onChanged: (v) => cubit.setCurrency(v!),
                items: [
                  for (final symbol in PreferencesCubit.currencies)
                    DropdownMenuItem(value: symbol, child: Text(symbol)),
                ],
              ),
            ),
          ],
        ),
      ],
      privacy: const [
        'Your products, shopping list and history are stored with your '
            'account.',
        'Statistics are calculated on this device from your own history.',
        'Changing the currency changes the symbol only. Prices are not '
            'converted.',
      ],
    );
  }
}

class BudgetSheet extends StatefulWidget {
  const BudgetSheet({super.key});

  @override
  State<BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<BudgetSheet> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: '${context.read<PreferencesCubit>().state.budget ~/ 100}',
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final amount = double.parse(_amount.text.trim().replaceAll(',', ''));
    context.read<PreferencesCubit>().setBudget((amount * 100).round());
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.lg,
      children: [
        Text('Monthly grocery budget', style: context.text.headlineSmall),
        TextFormField(
          controller: _amount,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: Validators.number(min: 0, max: 100000),
          decoration: InputDecoration(
            labelText: 'Amount',
            prefixText:
                '${context.select((PreferencesCubit c) => c.state.currency)} ',
            helperText: 'Enter 0 to turn it off',
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: _save, child: const Text('Save')),
        ),
      ],
    ),
  );
}
