import 'package:subtrack/core/core.dart';

import '../cubits/prefs_cubit.dart';
import '../tracker.dart';
import '../widgets/kit.dart';
import 'cards_page.dart';
import 'people_page.dart';

class TrackerSettingsPage extends StatelessWidget {
  const TrackerSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'SubTrack',
      sections: [
        SettingsSection(
          title: 'Money',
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
              label: 'Monthly limit',
              value: prefs.monthlyLimit > 0
                  ? prefs.money(prefs.monthlyLimit, decimals: 0)
                  : 'Off',
              onTap: () => context.sheet<void>((_) => const _LimitForm()),
            ),
            ListTile(
              title: const Text('Cards'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const CardsPage()),
            ),
            ListTile(
              title: const Text('Sharing'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const PeoplePage()),
            ),
          ],
        ),
        SettingsSection(
          title: 'Reminders and calendar',
          children: [
            ListTile(
              title: const Text('Before a renewal'),
              trailing: DropdownButton<int>(
                value: prefs.remindDays,
                underline: const SizedBox.shrink(),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1 day')),
                  DropdownMenuItem(value: 3, child: Text('3 days')),
                  DropdownMenuItem(value: 7, child: Text('7 days')),
                ],
                onChanged: (v) => cubit.save(prefs.copyWith(remindDays: v)),
              ),
            ),
            SwitchListTile(
              value: prefs.sundayFirst,
              onChanged: (v) => cubit.save(prefs.copyWith(sundayFirst: v)),
              title: const Text('Week starts on Sunday'),
            ),
          ],
        ),
      ],
      privacy: const [
        'Your subscriptions stay on this device while the app runs with its built-in demo server.',
        'SubTrack cannot see your bank account and never cancels anything for you.',
        'Of a card, only its name, last four digits and expiry month are stored.',
      ],
    );
  }
}

class _LimitForm extends StatefulWidget {
  const _LimitForm();

  @override
  State<_LimitForm> createState() => _LimitFormState();
}

class _LimitFormState extends State<_LimitForm> {
  final _form = GlobalKey<FormState>();
  late final _limit = TextEditingController(
    text: context.read<PrefsCubit>().state.monthlyLimit.toStringAsFixed(0),
  );

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<PrefsCubit>();
    cubit.save(
      cubit.state.copyWith(monthlyLimit: MoneyField.parse(_limit.text)),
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
        Text('Monthly limit', style: context.text.headlineSmall),
        const Text('You get an alert when your part goes above it.'),
        MoneyField(
          controller: _limit,
          label: 'Limit, 0 turns it off',
          symbol: context.prefs.symbol,
          allowZero: true,
        ),
        FilledButton(onPressed: _save, child: const Text('Save limit')),
      ],
    ),
  );
}
