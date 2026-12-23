import 'package:sleepwell/core/core.dart';

import '../../domain/analysis.dart';
import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import '../widgets/sleep_dial.dart';
import 'calculator_page.dart';
import 'routine_page.dart';
import '../widgets/moon.dart';

/// Sleep schedule for work and free days.
class BedtimePage extends StatelessWidget {
  const BedtimePage({super.key});

  Future<void> _pickWake(BuildContext context, {required bool free}) async {
    final cubit = context.read<PlanCubit>();
    final minutes = free ? cubit.state.freeWake : cubit.state.workWake;
    final picked = await showTimePicker(
      context: context,
      helpText: free ? 'Wake up on free days' : 'Wake up on work days',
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

  static String _clock(int minutes) =>
      Fmt.time(DateTime(2024, 1, 1, 0, minutes));

  @override
  Widget build(BuildContext context) {
    final plan = context.plan;
    final cubit = context.read<PlanCubit>();
    final tonight = context.watchTonight();
    final routine = context.watchRoutine().fold<int>(
      0,
      (s, r) => s + r.minutes,
    );
    final shift = (plan.freeWake - plan.workWake).abs();
    final jetlag = socialJetlag(context.watchNights(), plan);
    return Scaffold(
      appBar: AppBar(title: const Text('Bedtime')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Center(child: SleepDial(tonight: tonight)),
          const SizedBox(height: Gap.xl),
          Text(
            'Sleep goal ${hoursMinutes(Duration(minutes: plan.goalMinutes))}',
            style: context.text.titleMedium,
          ),
          Slider(
            value: plan.goalMinutes.toDouble(),
            min: 360,
            max: 600,
            divisions: 16,
            onChanged: (v) => cubit.save(plan.copyWith(goalMinutes: v.round())),
          ),
          Row(
            spacing: Gap.md,
            children: [
              for (final free in const [false, true])
                Expanded(
                  child: AppCard(
                    onTap: () => _pickWake(context, free: free),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          free ? 'Free days' : 'Work days',
                          style: context.text.labelLarge?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _clock(free ? plan.freeWake : plan.workWake),
                          style: context.text.headlineSmall,
                        ),
                        Text('wake up', style: context.text.bodySmall),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SectionHeader('Free days'),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var day = 1; day <= 7; day++)
                _DayToggle(
                  weekday: day,
                  selected: plan.freeDays.contains(day),
                  onTap: () => cubit.save(
                    plan.copyWith(
                      freeDays: plan.freeDays.contains(day)
                          ? ({...plan.freeDays}..remove(day))
                          : {...plan.freeDays, day},
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(
            shift > 60
                ? 'More than an hour between work and free days can feel like jet lag every Monday.'
                : jetlag == null
                ? 'Keep both wake times within an hour of each other.'
                : 'Your sleep moves by ${jetlag.abs()} min on free days. Under an hour is easy on your body clock.',
            style: context.text.bodyMedium?.copyWith(
              color: shift > 60
                  ? context.amber
                  : context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Pay back sleep debt'),
                  subtitle: const Text('Moves bedtime up to 45 min earlier'),
                  value: plan.repayDebt,
                  onChanged: (v) => cubit.save(plan.copyWith(repayDebt: v)),
                ),
                const Divider(indent: 16),
                ListTile(
                  title: const Text('Wind-down routine'),
                  subtitle: Text(
                    routine == 0
                        ? 'Not set up'
                        : '$routine min, from ${Fmt.time(tonight.windDown)}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push<void>(const RoutinePage()),
                ),
                const Divider(indent: 16),
                ListTile(
                  title: const Text('Sleep cycle calculator'),
                  subtitle: const Text('For naps, flights and odd mornings'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push<void>(const CalculatorPage()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayToggle extends StatelessWidget {
  const _DayToggle({
    required this.weekday,
    required this.selected,
    required this.onTap,
  });

  final int weekday;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = DateTime(2024, 1, weekday);
    return Semantics(
      button: true,
      selected: selected,
      label: Fmt.pattern('EEEE', date),
      excludeSemantics: true,
      child: InkResponse(
        radius: 24,
        onTap: onTap,
        child: CircleAvatar(
          radius: 20,
          backgroundColor: selected
              ? context.colors.primary
              : context.colors.surfaceContainerLow,
          child: Text(
            'MTWTFSS'[weekday - 1],
            style: context.text.labelLarge?.copyWith(
              color: selected ? context.colors.onPrimary : null,
            ),
          ),
        ),
      ),
    );
  }
}
