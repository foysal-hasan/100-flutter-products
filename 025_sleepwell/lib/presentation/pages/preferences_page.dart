import 'package:sleepwell/core/core.dart';

import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';

class PreferencesPage extends StatelessWidget {
  const PreferencesPage({super.key});

  Future<void> _pickWake(BuildContext context, {required bool free}) async {
    final cubit = context.read<PlanCubit>();
    final minutes = free ? cubit.state.freeWake : cubit.state.workWake;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked == null) return;
    final value = picked.hour * 60 + picked.minute;
    cubit.save(
      free
          ? cubit.state.copyWith(freeWake: value)
          : cubit.state.copyWith(workWake: value),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PlanCubit>();
    final plan = context.plan;
    return SettingsPage(
      appName: 'SleepWell',
      sections: [
        SettingsSection(
          title: 'Sleep plan',
          children: [
            ListTile(
              title: const Text('Sleep goal'),
              subtitle: const Text('Used for scores and sleep debt'),
              trailing: DropdownButton<int>(
                value: plan.goalMinutes,
                underline: const SizedBox.shrink(),
                items: [
                  for (var m = 360; m <= 600; m += 15)
                    DropdownMenuItem(
                      value: m,
                      child: Text(hoursMinutes(Duration(minutes: m))),
                    ),
                ],
                onChanged: (v) => cubit.save(plan.copyWith(goalMinutes: v)),
              ),
            ),
            for (final free in const [false, true])
              ListTile(
                title: Text(free ? 'Free days' : 'Work days'),
                subtitle: const Text('Wake-up time'),
                trailing: Text(
                  Fmt.time(
                    DateTime(
                      2024,
                      1,
                      1,
                      0,
                      free ? plan.freeWake : plan.workWake,
                    ),
                  ),
                  style: context.text.titleMedium,
                ),
                onTap: () => _pickWake(context, free: free),
              ),
            SwitchListTile(
              title: const Text('Pay back sleep debt'),
              subtitle: const Text('Plans up to 45 min extra a night'),
              value: plan.repayDebt,
              onChanged: (v) => cubit.save(plan.copyWith(repayDebt: v)),
            ),
          ],
        ),
      ],
      privacy: const [
        'SleepWell does not use the microphone or motion sensors.',
        'Nights, naps and dreams are only shown to you.',
        'Export everything as JSON here, or your nights as CSV from Trends.',
        'The app is a diary. It does not diagnose or treat sleep disorders.',
      ],
    );
  }
}
