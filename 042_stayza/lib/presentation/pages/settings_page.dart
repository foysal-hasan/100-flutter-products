import 'package:stayza/core/core.dart';

import '../cubits/preferences_cubit.dart';

class StaySettingsPage extends StatelessWidget {
  const StaySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesCubit>().state;
    final cubit = context.read<PreferencesCubit>();
    return SettingsPage(
      appName: 'Stayza',
      sections: [
        SettingsSection(
          title: 'Booking preferences',
          children: [
            SwitchListTile(
              title: const Text('Show total prices'),
              subtitle: const Text('Cards include cleaning and service fees'),
              value: prefs.showTotal,
              onChanged: cubit.setShowTotal,
            ),
            SwitchListTile(
              title: const Text('Prefer easy cancellation'),
              subtitle: const Text('New searches hide strict policies'),
              value: prefs.onlyRefundable,
              onChanged: cubit.setOnlyRefundable,
            ),
            ListTile(
              title: const Text('We usually travel as'),
              subtitle: Text(
                prefs.adults == 1 ? 'One adult' : '${prefs.adults} adults',
              ),
              trailing: QuantityStepper(
                value: prefs.adults,
                max: 8,
                onChanged: cubit.setAdults,
              ),
            ),
          ],
        ),
      ],
      privacy: const [
        'Hosts see your name and party size after you book, never your email '
            'address.',
        'Reviews are public and show your full name.',
        'Recently viewed homes stay on this device and can be cleared from the '
            'home screen.',
        'You can export or delete your data from this page at any time.',
      ],
    );
  }
}
