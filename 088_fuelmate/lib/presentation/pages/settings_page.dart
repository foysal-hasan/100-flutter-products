import 'package:fuelmate/core/core.dart';

import '../../domain/units.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/form_fields.dart';

class ProductSettingsPage extends StatelessWidget {
  const ProductSettingsPage({super.key});

  Future<void> _editAmount(
    BuildContext context, {
    required String title,
    required int? cents,
    required bool canClear,
    required void Function(int? cents) onSaved,
  }) async {
    final result = await context.sheet<(int?,)>(
      (_) => _AmountSheet(title: title, cents: cents, canClear: canClear),
    );
    if (result != null) onSaved(result.$1);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrefsCubit>();
    final prefs = context.prefs;
    return SettingsPage(
      appName: 'FuelMate',
      privacy: const [
        'Trips are typed in by you. Location is never read.',
        'Plates, documents and costs stay in your own log.',
        'Document numbers are stored as text. No scans are taken.',
        'Exports go to your clipboard only when you ask for them.',
      ],
      sections: [
        SettingsSection(
          title: 'Units',
          children: [
            RadioGroup<UnitSystem>(
              groupValue: prefs.units,
              onChanged: (units) => cubit.save(prefs.copyWith(units: units)),
              child: Column(
                children: [
                  for (final units in UnitSystem.values)
                    RadioListTile(value: units, title: Text(units.label)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Text('Currency', style: context.text.bodyLarge),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ChoiceChips<String>(
                      values: const [r'$', '€', '£', '¥', '₹'],
                      selected: prefs.symbol,
                      onSelected: (symbol) =>
                          cubit.save(prefs.copyWith(symbol: symbol)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Limits and claims',
          children: [
            ListTile(
              title: const Text('Monthly budget per vehicle'),
              trailing: Text(
                prefs.budgetCents == null
                    ? 'Off'
                    : prefs.money(prefs.budgetCents!),
                style: context.text.titleSmall,
              ),
              onTap: () => _editAmount(
                context,
                title: 'Monthly budget',
                cents: prefs.budgetCents,
                canClear: true,
                onSaved: (cents) =>
                    cubit.save(prefs.copyWith(budgetCents: () => cents)),
              ),
            ),
            ListTile(
              title: const Text('Business rate per km'),
              trailing: Text(
                prefs.money(prefs.claimCentsPerKm),
                style: context.text.titleSmall,
              ),
              onTap: () => _editAmount(
                context,
                title: 'Business rate per km',
                cents: prefs.claimCentsPerKm,
                canClear: false,
                onSaved: (cents) =>
                    cubit.save(prefs.copyWith(claimCentsPerKm: cents)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Text(
                    'Warn before documents expire',
                    style: context.text.bodyLarge,
                  ),
                  ChoiceChips<int>(
                    values: const [7, 14, 30, 60],
                    selected: prefs.warnDays,
                    labelOf: (days) => '$days days',
                    onSelected: (days) =>
                        cubit.save(prefs.copyWith(warnDays: days)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Pops with a one-field record so a cleared amount differs from a dismissal.
class _AmountSheet extends StatefulWidget {
  const _AmountSheet({
    required this.title,
    required this.cents,
    required this.canClear,
  });

  final String title;
  final int? cents;
  final bool canClear;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.cents == null ? '' : fieldNumber(widget.cents! / 100),
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.pop<(int?,)>(((double.parse(_amount.text) * 100).round(),));
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(widget.title, style: context.text.titleLarge),
        NumberField(
          controller: _amount,
          label: 'Amount',
          unit: context.prefs.symbol,
          min: 0.01,
          max: 1000000,
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
        if (widget.canClear && widget.cents != null)
          TextButton(
            onPressed: () => context.pop<(int?,)>((null,)),
            child: const Text('Turn off'),
          ),
      ],
    ),
  );
}
