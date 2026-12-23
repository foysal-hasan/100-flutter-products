import 'package:cinelog/core/core.dart';

import '../../domain/film.dart';
import '../../domain/viewing.dart';
import '../cubits/preferences_cubit.dart';
import '../film_context.dart';

class CinelogSettingsPage extends StatelessWidget {
  const CinelogSettingsPage({super.key});

  @override
  Widget build(BuildContext context) => const SettingsPage(
    appName: 'CineLog',
    sections: [_DiarySection(), _ServicesSection()],
    privacy: [
      'Your diary is private. Members see only what they rate themselves.',
      'Taste matches are computed on this device.',
      'You can export every entry as JSON at any time.',
    ],
  );
}

class _DiarySection extends StatelessWidget {
  const _DiarySection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PreferencesCubit>();
    return SettingsSection(
      title: 'Diary',
      children: [
        ListTile(
          title: const Text('Yearly goal'),
          subtitle: Text('${prefs.yearlyGoal} films'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Lower goal',
                onPressed: prefs.yearlyGoal <= 5
                    ? null
                    : () => cubit.save(
                        prefs.copyWith(yearlyGoal: prefs.yearlyGoal - 5),
                      ),
                icon: const Icon(Icons.remove_rounded),
              ),
              IconButton(
                tooltip: 'Raise goal',
                onPressed: prefs.yearlyGoal >= 365
                    ? null
                    : () => cubit.save(
                        prefs.copyWith(yearlyGoal: prefs.yearlyGoal + 5),
                      ),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('I usually watch', style: context.text.bodyLarge),
              const SizedBox(height: Gap.sm),
              ChoiceChips<Venue>(
                values: Venue.values,
                selected: prefs.usualVenue,
                labelOf: (v) => v.label,
                onSelected: (v) => cubit.save(prefs.copyWith(usualVenue: v)),
              ),
            ],
          ),
        ),
        SwitchListTile(
          title: const Text('Cover spoilers'),
          value: prefs.hideSpoilers,
          onChanged: (v) => cubit.save(prefs.copyWith(hideSpoilers: v)),
        ),
        SwitchListTile(
          title: const Text('Week starts on Monday'),
          value: prefs.weekStartsOnMonday,
          onChanged: (v) => cubit.save(prefs.copyWith(weekStartsOnMonday: v)),
        ),
      ],
    );
  }
}

class _ServicesSection extends StatelessWidget {
  const _ServicesSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final services = {
      for (final f in context.all<Film>()) ...f.services,
    }.toList()..sort();
    return SettingsSection(
      title: 'My streaming services',
      children: [
        for (final service in services)
          CheckboxListTile(
            title: Text(service),
            value: prefs.services.contains(service),
            onChanged: (selected) => context.read<PreferencesCubit>().save(
              prefs.copyWith(
                services: selected ?? false
                    ? {...prefs.services, service}
                    : ({...prefs.services}..remove(service)),
              ),
            ),
          ),
      ],
    );
  }
}
