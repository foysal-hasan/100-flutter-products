import 'package:inkpad/core/core.dart';

import '../cubits/prefs_cubit.dart';

class InkpadSettingsPage extends StatelessWidget {
  const InkpadSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PrefsCubit>();
    final prefs = cubit.state;
    return SettingsPage(
      appName: 'Inkpad',
      privacy: const [
        'Your notes and journal are readable by you only.',
        'Inkpad does not scan notes for advertising.',
        'Notes in the trash are deleted for good after the period you choose.',
        'Copy any note as Markdown, or export everything from Settings.',
      ],
      sections: [
        SettingsSection(
          title: 'Reading and writing',
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Text size', style: context.text.bodyLarge),
                  const SizedBox(height: 10),
                  SegmentedButton<TextSize>(
                    showSelectedIcon: false,
                    segments: [
                      for (final size in TextSize.values)
                        ButtonSegment(value: size, label: Text(size.label)),
                    ],
                    selected: {prefs.textSize},
                    onSelectionChanged: (v) =>
                        cubit.save(prefs.copyWith(textSize: v.first)),
                  ),
                  const SizedBox(height: Gap.md),
                  Text(
                    'Make it simple, then make it kind.',
                    style: context.text.bodyLarge?.copyWith(
                      fontSize:
                          context.text.bodyLarge!.fontSize! *
                          prefs.textSize.scale,
                    ),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Journal prompts'),
              subtitle: const Text('A question to start from every day'),
              value: prefs.showPrompt,
              onChanged: (v) => cubit.save(prefs.copyWith(showPrompt: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Trash',
          children: [
            for (final days in const [7, 30, 90])
              ListTile(
                title: Text('Keep for $days days'),
                trailing: prefs.trashDays == days
                    ? Icon(Icons.check_rounded, color: context.colors.primary)
                    : null,
                onTap: () => cubit.save(prefs.copyWith(trashDays: days)),
              ),
          ],
        ),
      ],
    );
  }
}
