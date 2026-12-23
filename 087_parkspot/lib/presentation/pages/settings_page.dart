import 'package:parkspot/core/core.dart';

import '../cubits/prefs_cubit.dart';

class ProductSettingsPage extends StatelessWidget {
  const ProductSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrefsCubit>();
    final prefs = context.prefs;
    return SettingsPage(
      appName: 'ParkSpot',
      privacy: const [
        'Your position on the map is a fixed demo point. GPS is never read.',
        'Plates and visits are used only for your sessions and receipts.',
        'Card numbers are checked on the device. Only the last four digits are '
            'stored.',
        'Reviews show the name on your profile.',
      ],
      sections: [
        SettingsSection(
          title: 'Parking',
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Remind me before my planned time',
                    style: context.text.bodyLarge,
                  ),
                  const SizedBox(height: 10),
                  ChoiceChips<int>(
                    values: const [5, 15, 30, 60],
                    selected: prefs.remindMinutes,
                    labelOf: (m) => '$m min',
                    onSelected: (m) =>
                        cubit.save(prefs.copyWith(remindMinutes: m)),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Miles and feet'),
              value: prefs.useMiles,
              onChanged: (v) => cubit.save(prefs.copyWith(useMiles: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Paying',
          children: [
            SwitchListTile(
              title: const Text('Use wallet first'),
              subtitle: const Text('The card pays whatever is missing'),
              value: prefs.walletFirst,
              onChanged: (v) => cubit.save(prefs.copyWith(walletFirst: v)),
            ),
            SwitchListTile(
              title: const Text('Automatic top-up'),
              subtitle: const Text(
                r'Adds $25 steps when the wallet runs short',
              ),
              value: prefs.autoTopUp,
              onChanged: prefs.walletFirst
                  ? (v) => cubit.save(prefs.copyWith(autoTopUp: v))
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}
