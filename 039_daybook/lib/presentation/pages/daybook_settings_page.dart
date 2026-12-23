import 'package:daybook/core/core.dart';

import '../cubits/lock_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../diary_context.dart';
import 'export_page.dart';
import 'set_passcode_page.dart';

/// Core settings page with Daybook's own preferences.
class DaybookSettingsPage extends StatelessWidget {
  const DaybookSettingsPage({super.key});

  Future<void> _toggleLock(BuildContext context, bool enable) async {
    if (enable) return context.push<void>(const SetPasscodePage());
    final ok = await context.confirm(
      title: 'Remove the passcode?',
      action: 'Remove',
    );
    if (ok && context.mounted) context.read<LockCubit>().disable();
  }

  @override
  Widget build(BuildContext context) {
    final lock = context.watch<LockCubit>().state;
    final prefs = context.prefs;
    final cubit = context.read<PrefsCubit>();
    return SettingsPage(
      appName: 'Daybook',
      sections: [
        SettingsSection(
          title: 'Privacy screen',
          children: [
            SwitchListTile(
              title: const Text('Passcode lock'),
              subtitle: const Text('Ask for four digits when the diary opens'),
              value: lock.enabled,
              onChanged: (v) => _toggleLock(context, v),
            ),
            if (lock.enabled) ...[
              ListTile(
                title: const Text('Change passcode'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push<void>(const SetPasscodePage()),
              ),
              ListTile(
                title: const Text('Lock now'),
                trailing: const Icon(Icons.lock_outline_rounded),
                onTap: context.read<LockCubit>().lock,
              ),
            ],
            SwitchListTile(
              title: const Text('Show text in lists'),
              subtitle: const Text('Turn off to list titles only'),
              value: prefs.showPreviews,
              onChanged: cubit.setShowPreviews,
            ),
          ],
        ),
        SettingsSection(
          title: 'Writing',
          children: [
            _Choice<int>(
              title: 'Daily goal',
              value: prefs.dailyWords,
              options: {
                for (final w in const [20, 50, 100, 200, 300, 500, 750])
                  w: '$w words',
              },
              onChanged: cubit.setDailyWords,
            ),
            _Choice<ReadingSize>(
              title: 'Reading size',
              value: prefs.readingSize,
              options: {for (final s in ReadingSize.values) s: s.label},
              onChanged: cubit.setReadingSize,
            ),
            _Choice<int>(
              title: 'Week starts on',
              value: prefs.weekStart,
              options: const {
                DateTime.monday: 'Monday',
                DateTime.saturday: 'Saturday',
                DateTime.sunday: 'Sunday',
              },
              onChanged: cubit.setWeekStart,
            ),
            ListTile(
              title: const Text('Export as Markdown'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const ExportPage()),
            ),
          ],
        ),
      ],
      privacy: const [
        'Your diary stays on this device while the demo backend is active.',
        'The passcode is a privacy screen. Entries are not encrypted, so '
            'someone with access to the device storage could read them.',
        'Exports go to your clipboard and nowhere else.',
        'Daybook never analyses your writing outside this device.',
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
