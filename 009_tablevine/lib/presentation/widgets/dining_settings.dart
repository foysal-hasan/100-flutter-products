import 'package:tablevine/core/core.dart';

import '../cubits/preferences_cubit.dart';
import '../cubits/search_cubit.dart';

class DiningSettings extends StatelessWidget {
  const DiningSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PreferencesCubit>();
    final search = context.read<SearchCubit>();
    final preferences = context.watch<PreferencesCubit>().state;
    return SettingsPage(
      appName: 'TableVine',
      sections: [
        SettingsSection(
          title: 'Usual evening',
          children: [
            ListTile(
              title: const Text('Guests'),
              trailing: QuantityStepper(
                value: preferences.party,
                max: 12,
                onChanged: (v) {
                  cubit.setParty(v);
                  search.set(party: v);
                },
              ),
            ),
            ListTile(
              title: const Text('Arrival'),
              trailing: DropdownButton<int>(
                value: preferences.arrivalHour,
                underline: const SizedBox.shrink(),
                onChanged: (v) {
                  cubit.setArrivalHour(v!);
                  search.set(hour: v);
                },
                items: [
                  for (final hour in PreferencesCubit.arrivalChoices)
                    DropdownMenuItem(value: hour, child: Text('$hour:00')),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Prefer a table outside'),
              value: preferences.preferOutdoor,
              onChanged: cubit.setPreferOutdoor,
            ),
            ListTile(
              title: const Text('Remind me'),
              trailing: DropdownButton<int>(
                value: preferences.reminderHours,
                underline: const SizedBox.shrink(),
                onChanged: (v) => cubit.setReminderHours(v!),
                items: [
                  for (final hours in PreferencesCubit.reminderChoices)
                    DropdownMenuItem(
                      value: hours,
                      child: Text('$hours hours before'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
      privacy: const [
        'Restaurants receive your name, party size, dietary needs and note for '
            'the booking, nothing else.',
        'Guest names stay in your account. Only their dietary needs are passed '
            'on, without a name.',
        'Your diary, bills and private notes are visible to you alone.',
      ],
    );
  }
}
