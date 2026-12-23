import 'package:radiogarden/core/core.dart';

import '../cubits/radio_prefs.dart';

class RadioSettingsPage extends StatelessWidget {
  const RadioSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<RadioPrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'RadioDial',
      privacy: const [
        'RadioDial needs no account. Listening history, songs and alarms stay '
            'on this device.',
        'A station you add is contacted only when you play it.',
        'Reset or export your data at any time from Settings.',
      ],
      sections: [
        SettingsSection(
          title: 'Listening',
          children: [
            SwitchListTile(
              title: const Text('Play when the app opens'),
              subtitle: const Text('Resumes the last station'),
              value: prefs.playOnLaunch,
              onChanged: (v) => cubit.save(prefs.copyWith(playOnLaunch: v)),
            ),
            _Choice(
              title: 'Quality',
              value: prefs.kbps,
              options: const {
                64: 'Data saver, 64',
                128: 'Normal, 128',
                320: 'High, 320',
              },
              onChanged: (v) => cubit.save(prefs.copyWith(kbps: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Programmes and recordings',
          children: [
            _Choice(
              title: 'Announce followed shows',
              value: prefs.aheadHours,
              options: const {
                1: '1 hour ahead',
                6: '6 hours ahead',
                24: '1 day ahead',
              },
              onChanged: (v) => cubit.save(prefs.copyWith(aheadHours: v)),
            ),
            _Choice(
              title: 'Recording space',
              value: prefs.storageMegabytes,
              options: const {
                250: '250 MB',
                500: '500 MB',
                1000: '1 GB',
                5000: '5 GB',
              },
              onChanged: (v) => cubit.save(prefs.copyWith(storageMegabytes: v)),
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
    required this.options,
    required this.onChanged,
  });

  final String title;
  final int value;
  final Map<int, String> options;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: DropdownButton<int>(
      value: value,
      underline: const SizedBox.shrink(),
      items: [
        for (final MapEntry(key: option, value: label) in options.entries)
          DropdownMenuItem(value: option, child: Text(label)),
      ],
      onChanged: onChanged,
    ),
  );
}
