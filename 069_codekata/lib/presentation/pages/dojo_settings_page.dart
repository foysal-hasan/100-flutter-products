import 'package:codekata/core/core.dart';

import '../cubits/settings_cubit.dart';
import '../dojo_context.dart';
import '../widgets/code_block.dart';

class DojoSettingsPage extends StatelessWidget {
  const DojoSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<DojoSettingsCubit>();
    final settings = cubit.state;
    final tracks = context.watchDojo().tracks;
    return SettingsPage(
      appName: 'CodeKata',
      privacy: const [
        'Your code runs on this device and is never sent to a server to run.',
        'Attempts, notes and snippets are visible only to you.',
        'You can export or delete your data at any time.',
      ],
      sections: [
        SettingsSection(
          title: 'Practice',
          children: [
            ListTile(
              title: const Text('Daily goal'),
              subtitle: const Text('Quiz answers a day'),
              trailing: DropdownButton<int>(
                value: settings.dailyGoal,
                underline: const SizedBox.shrink(),
                items: [
                  for (final n in {5, 10, 20, 30, 50, settings.dailyGoal})
                    DropdownMenuItem(value: n, child: Text('$n')),
                ],
                onChanged: (v) => cubit.save(settings.copyWith(dailyGoal: v)),
              ),
            ),
            ListTile(
              title: const Text('Sprint length'),
              trailing: DropdownButton<int>(
                value: settings.sprintSeconds,
                underline: const SizedBox.shrink(),
                items: [
                  for (final n in {30, 60, 90, 120, settings.sprintSeconds})
                    DropdownMenuItem(value: n, child: Text('$n seconds')),
                ],
                onChanged: (v) =>
                    cubit.save(settings.copyWith(sprintSeconds: v)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tracks in mixed practice',
                    style: context.text.bodyLarge,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final t in tracks)
                        FilterChip(
                          label: Text(t),
                          selected: settings.uses(t),
                          selectedColor: context
                              .trackColor(t)
                              .withValues(alpha: 0.25),
                          onSelected: (on) {
                            final now = {
                              for (final x in tracks)
                                if (settings.uses(x)) x,
                            };
                            on ? now.add(t) : now.remove(t);
                            if (now.isEmpty) {
                              context.toast('Keep at least one track');
                              return;
                            }
                            cubit.save(
                              settings.copyWith(
                                tracks: now.length == tracks.length ? {} : now,
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SettingsSection(
          title: 'Editor',
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Code size ${settings.fontSize}',
                    style: context.text.bodyLarge,
                  ),
                  Slider(
                    value: settings.fontSize.toDouble(),
                    min: 11,
                    max: 20,
                    divisions: 9,
                    onChanged: (v) =>
                        cubit.save(settings.copyWith(fontSize: v.round())),
                  ),
                  const CodeBlock('const kata = practice => skill;'),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Automatic indentation'),
              value: settings.autoIndent,
              onChanged: (v) => cubit.save(settings.copyWith(autoIndent: v)),
            ),
          ],
        ),
      ],
    );
  }
}
