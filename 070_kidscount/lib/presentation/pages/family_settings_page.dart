import 'package:kidscount/core/core.dart';

import '../cubits/settings_cubit.dart';
import '../family_context.dart';
import 'player_form_page.dart';

/// Settings for parents, behind the gate.
class FamilySettingsPage extends StatelessWidget {
  const FamilySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<FamilySettingsCubit>();
    final settings = cubit.state;
    final players = context.watchFamily().players;
    return SettingsPage(
      appName: 'KidsCount',
      privacy: const [
        'There are no ads, no purchases and no links to other apps or websites.',
        'A nickname is enough. Games and stickers stay on this device.',
        'Nothing about your child is sent to anyone.',
        'Removing a child deletes all of its games and stickers.',
      ],
      sections: [
        SettingsSection(
          title: 'Play time',
          children: [
            _Choice(
              title: 'Daily limit for each child',
              value: settings.dailyMinutes,
              values: const [0, 10, 15, 20, 30, 45, 60],
              labelOf: (v) => v == 0 ? 'No limit' : '$v minutes',
              onChanged: (v) => cubit.save(settings.copyWith(dailyMinutes: v)),
            ),
            _Choice(
              title: 'Tasks in a game',
              value: settings.rounds,
              values: const [3, 5, 8, 10],
              labelOf: (v) => '$v',
              onChanged: (v) => cubit.save(settings.copyWith(rounds: v)),
            ),
            _Choice(
              title: 'Point out the answer',
              value: settings.showAnswerAfter,
              values: const [1, 2, 3],
              labelOf: (v) => v == 1 ? 'after 1 miss' : 'after $v misses',
              onChanged: (v) =>
                  cubit.save(settings.copyWith(showAnswerAfter: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Comfort',
          children: [
            SwitchListTile(
              title: const Text('Vibration'),
              value: settings.isVibrating,
              onChanged: (v) => cubit.save(settings.copyWith(isVibrating: v)),
            ),
            SwitchListTile(
              title: const Text('Calm mode'),
              subtitle: const Text('Less movement on the screen'),
              value: settings.isCalm,
              onChanged: (v) => cubit.save(settings.copyWith(isCalm: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Children',
          children: [
            for (final p in players)
              ListTile(
                title: Text(p.name),
                subtitle: Text('${p.age} years, ${p.animal.label}'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push<void>(PlayerFormPage(player: p)),
              ),
            ListTile(
              leading: const Icon(Icons.add_rounded),
              title: const Text('Add a child'),
              onTap: () => context.push<void>(const PlayerFormPage()),
            ),
          ],
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.value,
    required this.values,
    required this.labelOf,
    required this.onChanged,
  });

  final String title;
  final int value;
  final List<int> values;
  final String Function(int) labelOf;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: DropdownButton<int>(
      value: value,
      underline: const SizedBox.shrink(),
      items: [
        for (final v in {...values, value})
          DropdownMenuItem(value: v, child: Text(labelOf(v))),
      ],
      onChanged: (v) => onChanged(v ?? value),
    ),
  );
}
