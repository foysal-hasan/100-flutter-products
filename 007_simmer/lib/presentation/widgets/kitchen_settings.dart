import 'package:simmer/core/core.dart';

import '../../domain/measure.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/staples_page.dart';

class KitchenSettings extends StatelessWidget {
  const KitchenSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PreferencesCubit>();
    final preferences = context.watch<PreferencesCubit>().state;
    return SettingsPage(
      appName: 'Simmer',
      sections: [
        SettingsSection(
          title: 'Cooking',
          children: [
            ListTile(
              title: const Text('Measurements'),
              trailing: DropdownButton<MeasureSystem>(
                value: preferences.system,
                underline: const SizedBox.shrink(),
                onChanged: (v) => cubit.setSystem(v!),
                items: const [
                  DropdownMenuItem(
                    value: MeasureSystem.metric,
                    child: Text('Grams, ml'),
                  ),
                  DropdownMenuItem(
                    value: MeasureSystem.us,
                    child: Text('Ounces, cups'),
                  ),
                ],
              ),
            ),
            ListTile(
              title: const Text('I usually cook for'),
              trailing: QuantityStepper(
                value: preferences.servings,
                max: 12,
                onChanged: cubit.setServings,
              ),
            ),
            ListTile(
              title: const Text('Cooks per week goal'),
              trailing: QuantityStepper(
                value: preferences.weeklyGoal,
                max: 14,
                onChanged: cubit.setWeeklyGoal,
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Planning',
          children: [
            ListTile(
              title: const Text('Week starts on'),
              trailing: DropdownButton<int>(
                value: preferences.firstWeekday,
                underline: const SizedBox.shrink(),
                onChanged: (v) => cubit.setFirstWeekday(v!),
                items: const [
                  DropdownMenuItem(
                    value: DateTime.monday,
                    child: Text('Monday'),
                  ),
                  DropdownMenuItem(
                    value: DateTime.saturday,
                    child: Text('Saturday'),
                  ),
                  DropdownMenuItem(
                    value: DateTime.sunday,
                    child: Text('Sunday'),
                  ),
                ],
              ),
            ),
            ListTile(
              title: const Text('Staples'),
              subtitle: Text('${preferences.staples.length} always in'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const StaplesPage()),
            ),
          ],
        ),
      ],
      privacy: const [
        'Recipes you write, notes and your cooking journal belong to your '
            'account and are not shared with other cooks.',
        'Preferences, staples and the ingredients you tick stay on this '
            'device.',
        'Simmer does not track location and contains no advertising.',
      ],
    );
  }
}
