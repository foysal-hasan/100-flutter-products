import 'package:worldclock/core/core.dart';

import '../cubits/prefs_cubit.dart';
import '../widgets/city_picker.dart';
import '../widgets/common.dart';

class ProductSettingsPage extends StatelessWidget {
  const ProductSettingsPage({super.key});

  Future<void> _pickHome(BuildContext context) async {
    final cubit = context.read<PrefsCubit>();
    final city = await pickCity(context, title: 'Home city');
    if (city != null) {
      cubit.save(cubit.state.copyWith(homeCityId: () => city.id));
    }
  }

  Future<void> _pickHours(BuildContext context, {required bool isStart}) async {
    final cubit = context.read<PrefsCubit>();
    final prefs = cubit.state;
    final minute = await pickMinute(
      context,
      isStart ? prefs.workStart : prefs.workEnd,
    );
    if (minute == null) return;
    cubit.save(
      isStart
          ? prefs.copyWith(workStart: minute)
          : prefs.copyWith(workEnd: minute),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrefsCubit>();
    final prefs = context.prefs;
    return SettingsPage(
      appName: 'WorldClock',
      privacy: const [
        'Cities, people, meetings and alarms stay on this device in demo mode.',
        'Your home city is guessed from the time zone, never from location.',
        'Contacts and calendars on the phone are not read.',
        'Alarms and timers run inside the app and are not sent anywhere.',
      ],
      sections: [
        SettingsSection(
          title: 'Clocks',
          children: [
            ListTile(
              title: const Text('Home city'),
              subtitle: Text(
                prefs.homeCityId == null
                    ? '${prefs.home.name}, from this device'
                    : prefs.home.name,
              ),
              trailing: prefs.homeCityId == null
                  ? const Icon(Icons.chevron_right_rounded)
                  : TextButton(
                      onPressed: () =>
                          cubit.save(prefs.copyWith(homeCityId: () => null)),
                      child: const Text('Use device'),
                    ),
              onTap: () => _pickHome(context),
            ),
            SwitchListTile(
              title: const Text('24-hour clock'),
              value: prefs.use24Hour,
              onChanged: (v) => cubit.save(prefs.copyWith(use24Hour: v)),
            ),
            SwitchListTile(
              title: const Text('Show seconds'),
              value: prefs.showSeconds,
              onChanged: (v) => cubit.save(prefs.copyWith(showSeconds: v)),
            ),
          ],
        ),
        SettingsSection(
          title: 'Meetings and alarms',
          children: [
            ListTile(
              title: const Text('Your day starts'),
              trailing: Text(
                prefs.minuteOfDay(prefs.workStart),
                style: context.text.titleSmall,
              ),
              onTap: () => _pickHours(context, isStart: true),
            ),
            ListTile(
              title: const Text('Your day ends'),
              trailing: Text(
                prefs.minuteOfDay(prefs.workEnd),
                style: context.text.titleSmall,
              ),
              onTap: () => _pickHours(context, isStart: false),
            ),
            SwitchListTile(
              title: const Text('Week starts on Sunday'),
              value: prefs.weekStartsSunday,
              onChanged: (v) => cubit.save(prefs.copyWith(weekStartsSunday: v)),
            ),
            ListTile(
              title: const Text('Snooze minutes'),
              trailing: QuantityStepper(
                value: prefs.snoozeMinutes,
                max: 30,
                onChanged: (v) => cubit.save(prefs.copyWith(snoozeMinutes: v)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
