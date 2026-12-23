import 'package:moodlight/core/core.dart';

import '../../domain/mood_entry.dart';
import '../cubits/lock_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/mood_context.dart';
import '../widgets/mood_face.dart';
import 'activities_page.dart';
import 'goals_page.dart';
import 'pin_page.dart';

class MoodSettingsPage extends StatelessWidget {
  const MoodSettingsPage({super.key});

  /// Asks for a new PIN twice.
  Future<void> _setPin(BuildContext context) async {
    final lock = context.read<LockCubit>();
    final first = await context.push<String>(
      Builder(
        builder: (context) => PinPage(
          title: 'Choose a PIN',
          message: 'Four digits you will remember.',
          onComplete: (pin) {
            context.pop(pin);
            return null;
          },
        ),
      ),
    );
    if (first == null || !context.mounted) return;
    final isConfirmed = await context.push<bool>(
      Builder(
        builder: (context) => PinPage(
          title: 'Once more',
          message: 'Enter the same PIN again.',
          onComplete: (pin) {
            if (pin != first) return 'The PINs differ, try again';
            context.pop(true);
            return null;
          },
        ),
      ),
    );
    if (isConfirmed ?? false) await lock.setPin(first);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final cubit = context.read<PrefsCubit>();
    final hasPin = context.watch<LockCubit>().state.hasPin;
    return SettingsPage(
      appName: 'Moodlight',
      privacy: const [
        'Your journal is visible to your account only and never used for ads.',
        'Insights are calculated on this device from what you wrote.',
        'Moodlight is a diary. It does not diagnose or treat anything.',
      ],
      sections: [
        SettingsSection(
          title: 'Check-in',
          children: [
            SwitchListTile(
              title: const Text('Ask about energy'),
              value: prefs.tracksEnergy,
              onChanged: (on) => cubit.setTracksEnergy(enabled: on),
            ),
            SwitchListTile(
              title: const Text('Ask about sleep'),
              value: prefs.tracksSleep,
              onChanged: (on) => cubit.setTracksSleep(enabled: on),
            ),
            SwitchListTile(
              title: const Text('Question of the day'),
              value: prefs.showsPrompt,
              onChanged: (on) => cubit.setShowsPrompt(enabled: on),
            ),
            ListTile(
              title: const Text('Activities'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const ActivitiesPage()),
            ),
            ListTile(
              title: const Text('Weekly goals'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(const GoalsPage()),
            ),
          ],
        ),
        SettingsSection(
          title: 'Mood colours',
          children: [
            for (final palette in MoodPalette.values)
              ListTile(
                title: Text(palette.label),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    spacing: 8,
                    children: [
                      for (final mood in Mood.values)
                        CustomPaint(
                          size: const Size.square(28),
                          painter: MoodFacePainter(
                            mood,
                            Color(palette.colors[mood.index]),
                          ),
                        ),
                    ],
                  ),
                ),
                trailing: palette == prefs.palette
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: context.colors.primary,
                      )
                    : null,
                onTap: () => cubit.setPalette(palette),
              ),
          ],
        ),
        SettingsSection(
          title: 'Privacy lock',
          children: [
            SwitchListTile(
              title: const Text('Lock with a PIN'),
              subtitle: const Text('Asked when you open or return to the app'),
              value: hasPin,
              onChanged: (on) =>
                  on ? _setPin(context) : context.read<LockCubit>().removePin(),
            ),
          ],
        ),
      ],
    );
  }
}
