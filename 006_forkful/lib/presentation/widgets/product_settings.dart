import 'package:forkful/core/core.dart';

import '../../domain/restaurant.dart';
import '../cubits/preferences_cubit.dart';

/// Settings with Forkful's own preferences on top.
class ForkfulSettings extends StatelessWidget {
  const ForkfulSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PreferencesCubit>();
    final preferences = context.watch<PreferencesCubit>().state;
    return SettingsPage(
      appName: 'Forkful',
      sections: [
        SettingsSection(
          title: 'Ordering',
          children: [
            ListTile(
              title: const Text('Diet'),
              subtitle: const Text('Fades dishes that do not fit'),
              trailing: DropdownButton<Diet?>(
                value: preferences.diet,
                underline: const SizedBox.shrink(),
                onChanged: cubit.setDiet,
                items: [
                  const DropdownMenuItem(child: Text('None')),
                  for (final diet in Diet.values)
                    DropdownMenuItem(value: diet, child: Text(diet.label)),
                ],
              ),
            ),
            ListTile(
              title: const Text('Usual tip'),
              subtitle: const Text('Preselected at checkout'),
              trailing: DropdownButton<int>(
                value: preferences.tipPercent,
                underline: const SizedBox.shrink(),
                onChanged: (v) => cubit.setTip(v!),
                items: [
                  for (final tip in PreferencesCubit.tipChoices)
                    DropdownMenuItem(
                      value: tip,
                      child: Text(tip == 0 ? 'None' : '$tip%'),
                    ),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Leave at the door'),
              value: preferences.contactless,
              onChanged: cubit.setContactless,
            ),
            SwitchListTile(
              title: const Text('Include cutlery'),
              value: preferences.cutlery,
              onChanged: cubit.setCutlery,
            ),
          ],
        ),
      ],
      privacy: const [
        'Card numbers and CVC codes are checked on the device and never saved. '
            'Only the network, the last four digits and the expiry date are.',
        'Your address and rider instructions are attached to each order so the '
            'restaurant and rider can deliver it.',
        'Reviews show the name on your account. You can edit or remove them '
            'under Account, My reviews.',
        'Recent searches and preferences stay on this device.',
      ],
    );
  }
}
