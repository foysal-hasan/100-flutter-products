import 'package:packlight/core/core.dart';

import '../../domain/weight.dart';
import '../cubits/preferences_cubit.dart';
import '../pack_context.dart';

class PackSettingsPage extends StatelessWidget {
  const PackSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesCubit>().state;
    final cubit = context.read<PreferencesCubit>();
    return SettingsPage(
      appName: 'PackLight',
      sections: [
        SettingsSection(
          title: 'Packing',
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<WeightUnit>(
                  showSelectedIcon: false,
                  segments: [
                    for (final unit in WeightUnit.values)
                      ButtonSegment(value: unit, label: Text(unit.label)),
                  ],
                  selected: {prefs.unit},
                  onSelectionChanged: (v) => cubit.setUnit(v.first),
                ),
              ),
            ),
            ListTile(
              title: const Text('Clothes last for'),
              subtitle: Text(
                '${plural(prefs.laundryEvery, 'day')}, then you wash',
              ),
              trailing: QuantityStepper(
                value: prefs.laundryEvery,
                min: 2,
                max: 14,
                onChanged: cubit.setLaundryEvery,
              ),
            ),
            ListTile(
              title: const Text('Remind me'),
              subtitle: Text('${plural(prefs.leadDays, 'day')} before a trip'),
              trailing: QuantityStepper(
                value: prefs.leadDays,
                max: 30,
                onChanged: cubit.setLeadDays,
              ),
            ),
            SwitchListTile(
              title: const Text('Group lists by bag'),
              subtitle: const Text('Instead of by category'),
              value: prefs.groupByBag,
              onChanged: cubit.setGroupByBag,
            ),
          ],
        ),
      ],
      privacy: const [
        'PackLight works without an account. Your lists stay on this device.',
        'Nothing you pack is shared unless you copy a list yourself.',
        'Export gives you everything the app knows as plain JSON.',
      ],
    );
  }
}
