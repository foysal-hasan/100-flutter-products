import 'package:petpals/core/core.dart';

import '../../domain/pet.dart';
import '../cubits/settings_cubit.dart';
import '../pet_scope.dart';
import 'home_page.dart';
import 'restricted_page.dart';

class PetSettingsPage extends StatelessWidget {
  const PetSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final settings = cubit.state;
    final view = context.watchPets();
    final restricted = view.members.where((m) => view.isQuiet(m.id)).length;
    return SettingsPage(
      appName: 'PetPals',
      sections: [
        SettingsSection(
          title: 'Care',
          children: [
            _MenuTile<int>(
              title: 'Remind me',
              value: settings.remindDays,
              values: const [0, 1, 3, 7],
              labelOf: (d) => switch (d) {
                0 => 'On the day',
                1 => '1 day before',
                _ => '$d days before',
              },
              onChanged: (d) => cubit.save(settings.copyWith(remindDays: d)),
            ),
            _MenuTile<WeightUnit>(
              title: 'Weight in',
              value: settings.unit,
              values: WeightUnit.values,
              labelOf: (u) => u == WeightUnit.kg ? 'Kilograms' : 'Pounds',
              onChanged: (u) => cubit.save(settings.copyWith(unit: u)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Adoption',
          children: [
            ListTile(
              title: const Text('Your home'),
              subtitle: Text(
                view.home.isComplete ? view.home.type.label : 'Not described',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const HomeProfilePage()),
            ),
            _MenuTile<PetSort>(
              title: 'Sort pets by',
              value: settings.defaultSort,
              values: PetSort.values,
              labelOf: (s) => s.label,
              onChanged: (s) => cubit.save(settings.copyWith(defaultSort: s)),
            ),
            SwitchListTile(
              title: const Text('Hide pets that do not fit'),
              value: settings.hideMisfits,
              onChanged: (on) => cubit.save(settings.copyWith(hideMisfits: on)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Neighbourhood',
          children: [
            _MenuTile<int>(
              title: 'Missing pets within',
              value: settings.alertRadiusKm,
              values: const [1, 2, 5, 10],
              labelOf: (km) => '$km km',
              onChanged: (km) =>
                  cubit.save(settings.copyWith(alertRadiusKm: km)),
            ),
            ListTile(
              title: const Text('Muted and blocked'),
              trailing: Text('$restricted'),
              onTap: () => context.push<void>(const RestrictedPage()),
            ),
          ],
        ),
      ],
      privacy: const [
        'Shelters see your home details only when you apply.',
        'Care plans, records and expenses are visible only to you.',
        'Lost and found alerts show your name to neighbours. Your phone number appears only in poster text you copy yourself.',
        'Reminder and display choices stay on this device.',
      ],
    );
  }
}

class _MenuTile<T> extends StatelessWidget {
  const _MenuTile({
    required this.title,
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onChanged,
  });

  final String title;
  final T value;
  final List<T> values;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        borderRadius: BorderRadius.circular(18),
        items: [
          for (final v in values)
            DropdownMenuItem(value: v, child: Text(labelOf(v))),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    ),
  );
}
