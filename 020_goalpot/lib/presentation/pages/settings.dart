import 'package:goalpot/core/core.dart';

import '../cubits/prefs_cubit.dart';
import '../pots.dart';
import '../widgets/kit.dart';
import 'finished_page.dart';
import 'order_page.dart';

class PotSettingsPage extends StatelessWidget {
  const PotSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'GoalPot',
      sections: [
        SettingsSection(
          title: 'Saving',
          children: [
            ListTile(
              title: const Text('Currency'),
              trailing: DropdownButton<String>(
                value: prefs.symbol,
                underline: const SizedBox.shrink(),
                items: [
                  for (final s in Prefs.symbols)
                    DropdownMenuItem(value: s, child: Text(s)),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(symbol: v)),
              ),
            ),
            InfoRow(
              label: 'Monthly target',
              value: prefs.money(prefs.monthlyTarget, decimals: 0),
              onTap: () => context.sheet<void>((_) => const _TargetForm()),
            ),
            SwitchListTile(
              value: prefs.capAtTarget,
              onChanged: (v) => cubit.save(prefs.copyWith(capAtTarget: v)),
              title: const Text('Stop at the target'),
              subtitle: const Text('Refuses deposits that overfill a pot'),
            ),
            SwitchListTile(
              value: prefs.warnWhenBehind,
              onChanged: (v) => cubit.save(prefs.copyWith(warnWhenBehind: v)),
              title: const Text('Tell me when I fall behind'),
            ),
          ],
        ),
        SettingsSection(
          title: 'Pots',
          children: [
            ListTile(
              title: const Text('Order of pots'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const OrderPage()),
            ),
            ListTile(
              title: const Text('Finished pots'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const FinishedPage()),
            ),
          ],
        ),
      ],
      privacy: const [
        'Your goals stay on this device while the app runs with its built-in demo server.',
        'GoalPot keeps count, it does not hold money. Put the real amount aside in your bank.',
        'People you save with are only names. They cannot see the pot.',
      ],
    );
  }
}

class _TargetForm extends StatefulWidget {
  const _TargetForm();

  @override
  State<_TargetForm> createState() => _TargetFormState();
}

class _TargetFormState extends State<_TargetForm> {
  final _form = GlobalKey<FormState>();
  late final _target = TextEditingController(
    text: context.read<PrefsCubit>().state.monthlyTarget.toStringAsFixed(0),
  );

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<PrefsCubit>();
    cubit.save(
      cubit.state.copyWith(monthlyTarget: MoneyField.parse(_target.text)),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Monthly target', style: context.text.headlineSmall),
        const Text('Fills the bar on your pots tab.'),
        MoneyField(
          controller: _target,
          label: 'Amount',
          symbol: context.prefs.symbol,
        ),
        FilledButton(onPressed: _save, child: const Text('Save target')),
      ],
    ),
  );
}
