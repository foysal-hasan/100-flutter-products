import 'package:brewhouse/core/core.dart';

import '../../domain/drink_config.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/stores_page.dart';

class CoffeeSettings extends StatelessWidget {
  const CoffeeSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PreferencesCubit>();
    final preferences = context.watch<PreferencesCubit>().state;
    return SettingsPage(
      appName: 'Brewhouse',
      sections: [
        SettingsSection(
          title: 'My coffee',
          children: [
            ListTile(
              title: const Text('Pickup store'),
              subtitle: Text(context.watchStore()?.name ?? 'None'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const StoresPage()),
            ),
            ListTile(
              title: const Text('Usual milk'),
              trailing: DropdownButton<Milk>(
                value: preferences.milk,
                underline: const SizedBox.shrink(),
                onChanged: (v) => cubit.setMilk(v!),
                items: [
                  for (final milk in Milk.values)
                    DropdownMenuItem(value: milk, child: Text(milk.label)),
                ],
              ),
            ),
            ListTile(
              title: const Text('Usual size'),
              trailing: DropdownButton<CupSize>(
                value: preferences.size,
                underline: const SizedBox.shrink(),
                onChanged: (v) => cubit.setSize(v!),
                items: [
                  for (final size in CupSize.values)
                    DropdownMenuItem(value: size, child: Text(size.label)),
                ],
              ),
            ),
            ListTile(
              title: const Text('Daily caffeine limit'),
              trailing: DropdownButton<int>(
                value: preferences.caffeineLimit,
                underline: const SizedBox.shrink(),
                onChanged: (v) => cubit.setCaffeineLimit(v!),
                items: [
                  for (final limit in PreferencesCubit.caffeineLimits)
                    DropdownMenuItem(value: limit, child: Text('$limit mg')),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Pay with Brew card first'),
              value: preferences.payWithCard,
              onChanged: cubit.setPayWithCard,
            ),
          ],
        ),
      ],
      privacy: const [
        'Orders, card movements and gifts are stored with your account so '
            'every store can find them.',
        'The caffeine estimate is calculated on this device from your orders '
            'and is never sent anywhere.',
        'Store distances are fixed demo values. The app does not ask for your '
            'location.',
      ],
    );
  }
}
