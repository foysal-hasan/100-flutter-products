import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../cubits/settings_cubit.dart';

class RideSettingsPage extends StatelessWidget {
  const RideSettingsPage({super.key});

  Future<void> _pick<T>(
    BuildContext context, {
    required String title,
    required Map<T, String> options,
    required T selected,
    required ValueChanged<T> onPicked,
  }) async {
    final value = await context.sheet<T>(
      (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.titleLarge),
          const SizedBox(height: 8),
          for (final MapEntry(:key, :value) in options.entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(value),
              trailing: key == selected
                  ? const Icon(Icons.check_rounded)
                  : null,
              onTap: () => context.pop(key),
            ),
        ],
      ),
    );
    if (value != null) onPicked(value);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return BlocBuilder<SettingsCubit, RideSettings>(
      builder: (context, s) => SettingsPage(
        appName: 'RideWave',
        privacy: const [
          'Your trips, places and contacts are used only to run RideWave.',
          'Drivers see your first name and pickup, never your destination '
              'history.',
          'Card numbers are never stored; we keep the last four digits.',
          'You can export or delete your data at any time from Settings.',
        ],
        sections: [
          SettingsSection(
            title: 'Riding',
            children: [
              ListTile(
                leading: const Icon(Icons.local_taxi_outlined),
                title: const Text('Preferred ride'),
                trailing: Text(s.defaultType.label),
                onTap: () => _pick(
                  context,
                  title: 'Preferred ride',
                  options: {for (final t in RideType.values) t: t.label},
                  selected: s.defaultType,
                  onPicked: (v) => cubit.change(s.copyWith(defaultType: v)),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.volume_off_outlined),
                title: const Text('Quiet ride'),
                subtitle: const Text('Let drivers know you prefer silence'),
                value: s.quiet,
                onChanged: (v) => cubit.change(s.copyWith(quiet: v)),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.straighten_rounded),
                title: const Text('Distances in miles'),
                value: s.miles,
                onChanged: (v) => cubit.change(s.copyWith(miles: v)),
              ),
            ],
          ),
          SettingsSection(
            title: 'Spending',
            children: [
              ListTile(
                leading: const Icon(Icons.savings_outlined),
                title: const Text('Monthly budget'),
                trailing: Text(
                  s.budgetCents == 0
                      ? 'Off'
                      : Fmt.money(s.budgetCents / 100, decimals: 0),
                ),
                onTap: () => _pick(
                  context,
                  title: 'Monthly ride budget',
                  options: {
                    0: 'Off',
                    for (final v in [10000, 25000, 40000, 60000])
                      v: Fmt.money(v / 100, decimals: 0),
                  },
                  selected: s.budgetCents,
                  onPicked: (v) => cubit.change(s.copyWith(budgetCents: v)),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.volunteer_activism_outlined),
                title: const Text('Suggested tip'),
                trailing: Text(s.tipPercent == 0 ? 'None' : '${s.tipPercent}%'),
                onTap: () => _pick(
                  context,
                  title: 'Suggested tip',
                  options: const {0: 'None', 10: '10%', 15: '15%', 20: '20%'},
                  selected: s.tipPercent,
                  onPicked: (v) => cubit.change(s.copyWith(tipPercent: v)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
