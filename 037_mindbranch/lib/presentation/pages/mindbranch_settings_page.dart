import 'package:mindbranch/core/core.dart';

import '../../domain/map_layout.dart';
import '../cubits/prefs_cubit.dart';

/// Core settings page with MindBranch's own preferences.
class MindBranchSettingsPage extends StatelessWidget {
  const MindBranchSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>().state;
    final cubit = context.read<PrefsCubit>();
    return SettingsPage(
      appName: 'MindBranch',
      sections: [
        SettingsSection(
          title: 'Canvas',
          children: [
            _Choice<MapLayout>(
              title: 'Arrange new maps as',
              value: prefs.layout,
              options: {for (final l in MapLayout.values) l: l.label},
              onChanged: cubit.setLayout,
            ),
            SwitchListTile(
              title: const Text('Keep maps tidy'),
              subtitle: const Text('Rearrange whenever an idea is added'),
              value: prefs.autoTidy,
              onChanged: cubit.setAutoTidy,
            ),
            SwitchListTile(
              title: const Text('Dotted grid'),
              value: prefs.showGrid,
              onChanged: cubit.setShowGrid,
            ),
          ],
        ),
        SettingsSection(
          title: 'Library',
          children: [
            _Choice<int>(
              title: 'Keep deleted maps for',
              value: prefs.keepDeletedDays,
              options: const {7: '7 days', 30: '30 days', 90: '90 days'},
              onChanged: cubit.setKeepDeletedDays,
            ),
          ],
        ),
      ],
      privacy: const [
        'Your maps, notes and versions stay on this device while the demo '
            'backend is active.',
        'Copied outlines go to your clipboard and nowhere else.',
        'MindBranch never reads your maps for advertising or training.',
      ],
    );
  }
}

class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String title;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    trailing: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.primary,
          fontWeight: FontWeight.w600,
        ),
        items: [
          for (final MapEntry(key: option, value: label) in options.entries)
            DropdownMenuItem(value: option, child: Text(label)),
        ],
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    ),
  );
}
