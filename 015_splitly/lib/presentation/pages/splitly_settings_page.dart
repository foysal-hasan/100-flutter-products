import 'package:splitly/core/core.dart';

import '../../domain/money.dart';
import '../../domain/reminder.dart';
import '../../domain/split.dart';
import '../book_context.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/common.dart';

class SplitlySettingsPage extends StatelessWidget {
  const SplitlySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watchPreferences();
    final cubit = context.read<PreferencesCubit>();
    return SettingsPage(
      appName: 'Splitly',
      sections: [
        SettingsSection(
          title: 'Groups and expenses',
          children: [
            ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: const Text('Currency of new groups'),
              trailing: Text(
                prefs.currency.code,
                style: context.text.labelLarge,
              ),
              onTap: () async {
                final value = await pickOption<Currency>(
                  context,
                  title: 'Currency of new groups',
                  values: Currency.values,
                  selected: prefs.currency,
                  labelOf: (c) => '${c.code} ${c.symbol}',
                );
                if (value != null) cubit.set(currency: value);
              },
            ),
            ListTile(
              leading: const Icon(Icons.call_split_rounded),
              title: const Text('Open the split editor with'),
              trailing: Text(
                prefs.splitMode.label,
                style: context.text.labelLarge,
              ),
              onTap: () async {
                final value = await pickOption<SplitMode>(
                  context,
                  title: 'Open the split editor with',
                  values: SplitMode.values,
                  selected: prefs.splitMode,
                  labelOf: (m) => m.label,
                );
                if (value != null) cubit.set(splitMode: value);
              },
            ),
            SwitchListTile(
              secondary: const Icon(Icons.inventory_2_outlined),
              title: const Text('Show archived groups'),
              value: prefs.showsArchived,
              onChanged: (v) => cubit.set(showsArchived: v),
            ),
          ],
        ),
        SettingsSection(
          title: 'Reminders',
          children: [
            ListTile(
              leading: const Icon(Icons.waving_hand_outlined),
              title: const Text('Tone of reminders'),
              subtitle: Text(prefs.tone.label),
              onTap: () async {
                final value = await pickOption<ReminderTone>(
                  context,
                  title: 'Tone of reminders',
                  values: ReminderTone.values,
                  selected: prefs.tone,
                  labelOf: (t) => t.label,
                );
                if (value != null) cubit.set(tone: value);
              },
            ),
          ],
        ),
      ],
      privacy: const [
        'Splitly never moves money. It only remembers who paid what.',
        'Groups, people and comments stay on this device in demo mode.',
        'Contact details are for you only and are never messaged by the app.',
        'Reminders are copied as text. You decide where to send them.',
      ],
    );
  }
}
