import 'package:trailmark/core/core.dart';

import '../../domain/trail.dart';
import '../cubits/settings_cubit.dart';

class HikerSettingsPage extends StatelessWidget {
  const HikerSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final s = cubit.state;
    return SettingsPage(
      appName: 'TrailMark',
      privacy: const [
        'Your log, plans and lists are visible only to you.',
        'Reviews and condition reports show your name to other hikers.',
        'TrailMark never asks for your location.',
        'You can export or delete everything from Settings.',
      ],
      sections: [
        SettingsSection(
          title: 'Hiking',
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pace on flat ground', style: context.text.titleSmall),
                  Text(
                    '${s.distance(s.pace.kmh)} per hour, used for every time estimate',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<Pace>(
                      showSelectedIcon: false,
                      segments: [
                        for (final p in Pace.values)
                          ButtonSegment(value: p, label: Text(p.label)),
                      ],
                      selected: {s.pace},
                      onSelectionChanged: (v) =>
                          cubit.change(s.copyWith(pace: v.first)),
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              title: const Text('Weekly goal'),
              subtitle: Text(s.distance(s.weeklyGoal.toDouble())),
              trailing: QuantityStepper(
                value: s.weeklyGoal,
                min: 2,
                max: 80,
                onChanged: (v) => cubit.change(s.copyWith(weeklyGoal: v)),
              ),
            ),
            ListTile(
              title: const Text('Daylight buffer'),
              subtitle: Text('Finish ${s.sunsetMargin} min before sunset'),
              trailing: PopupMenuButton<int>(
                tooltip: 'Change daylight buffer',
                icon: const Icon(Icons.expand_more_rounded),
                initialValue: s.sunsetMargin,
                onSelected: (v) => cubit.change(s.copyWith(sunsetMargin: v)),
                itemBuilder: (_) => [
                  for (final m in [30, 60, 90, 120])
                    PopupMenuItem(value: m, child: Text('$m minutes')),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Miles and feet'),
              value: s.imperial,
              onChanged: (v) => cubit.change(s.copyWith(imperial: v)),
            ),
          ],
        ),
      ],
    );
  }
}
