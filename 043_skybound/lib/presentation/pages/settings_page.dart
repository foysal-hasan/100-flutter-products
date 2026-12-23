import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';
import '../../domain/fares.dart';
import '../../domain/seats.dart';
import '../cubits/preferences_cubit.dart';
import 'airport_page.dart';

class FlyerSettingsPage extends StatelessWidget {
  const FlyerSettingsPage({super.key});

  Future<void> _pickHome(BuildContext context) async {
    final cubit = context.read<PreferencesCubit>();
    final code = await context.push<String>(
      const AirportPage(title: 'Home airport'),
    );
    if (code != null) cubit.setHome(code);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PreferencesCubit>().state;
    final cubit = context.read<PreferencesCubit>();
    return SettingsPage(
      appName: 'Skybound',
      sections: [
        SettingsSection(
          title: 'Flying',
          children: [
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text('Home airport'),
              subtitle: Text('${Airport.of(prefs.home).city} (${prefs.home})'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pickHome(context),
            ),
            _ChoiceTile<CabinClass>(
              title: 'Usual cabin',
              values: CabinClass.values,
              selected: prefs.cabin,
              labelOf: (c) => c.label,
              onChanged: cubit.setCabin,
            ),
            _ChoiceTile<SeatPreference>(
              title: 'Seat I like',
              values: SeatPreference.values,
              selected: prefs.seat,
              labelOf: (s) => switch (s) {
                SeatPreference.window => 'Window',
                SeatPreference.aisle => 'Aisle',
                SeatPreference.any => 'Any',
              },
              onChanged: cubit.setSeat,
            ),
          ],
        ),
      ],
      privacy: const [
        'Passport details are stored with your account and used only to check '
            'that you may travel.',
        'Airlines receive the names and ages of the travellers you book for.',
        'Recent searches stay on this device.',
        'You can export or delete your data from this page at any time.',
      ],
    );
  }
}

class _ChoiceTile<T> extends StatelessWidget {
  const _ChoiceTile({
    required this.title,
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final String title;
  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        SizedBox(
          width: double.infinity,
          child: Text(title, style: context.text.bodyLarge),
        ),
        ChoiceChips<T>(
          values: values,
          selected: selected,
          labelOf: labelOf,
          onSelected: onChanged,
        ),
      ],
    ),
  );
}
