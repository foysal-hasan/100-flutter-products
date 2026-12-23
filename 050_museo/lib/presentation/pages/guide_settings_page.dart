import 'package:museo/core/core.dart';

import '../cubits/audio_cubit.dart';
import '../cubits/settings_cubit.dart';

class GuideSettingsPage extends StatelessWidget {
  const GuideSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<SettingsCubit>();
    final s = cubit.state;
    return SettingsPage(
      appName: 'Museo',
      privacy: const [
        'Your notes, albums and passport are visible only to you.',
        'Museo does not track where you are in the building.',
        'Ticket details are kept to let you in and to refund you.',
        'You can export or delete your data from Settings.',
      ],
      sections: [
        SettingsSection(
          title: 'Getting around',
          children: [
            SwitchListTile(
              title: const Text('Step-free routes'),
              subtitle: const Text('Always use the lift'),
              value: s.stepFree,
              onChanged: (v) => cubit.change(s.copyWith(stepFree: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Audio guide',
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Usual speed', style: context.text.titleSmall),
                  const SizedBox(height: 10),
                  ChoiceChips<double>(
                    values: AudioCubit.speeds,
                    selected: s.speed,
                    labelOf: (v) => '${v}x',
                    onSelected: (v) {
                      cubit.change(s.copyWith(speed: v));
                      context.read<AudioCubit>().setSpeed(v);
                    },
                  ),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Stamp passport after listening'),
              value: s.autoSeen,
              onChanged: (v) => cubit.change(s.copyWith(autoSeen: v)),
            ),
            SwitchListTile(
              title: const Text('Larger stories'),
              subtitle: const Text('For labels and read-along text'),
              value: s.largeText,
              onChanged: (v) => cubit.change(s.copyWith(largeText: v)),
            ),
          ],
        ),
      ],
    );
  }
}
