import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import '../cubits/air_actions.dart';
import '../cubits/radio_prefs.dart';
import '../cubits/tuner_cubit.dart';
import '../widgets/now_playing_bar.dart';
import 'alarm_form_page.dart';

/// Sleep timer and wake-up alarms.
class BedsidePage extends StatelessWidget {
  const BedsidePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Bedside'),
      actions: [
        IconButton(
          tooltip: 'New alarm',
          onPressed: () => context.push<void>(const AlarmFormPage()),
          icon: const Icon(Icons.add_alarm_rounded),
        ),
      ],
    ),
    bottomNavigationBar: const NowPlayingBar(),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: const [_SleepCard(), _Alarms()],
    ),
  );
}

class _SleepCard extends StatelessWidget {
  const _SleepCard();

  @override
  Widget build(BuildContext context) {
    final tuner = context.watch<TunerCubit>();
    final prefs = context.watch<RadioPrefsCubit>();
    final left = tuner.state.sleepRemaining;
    final total = tuner.state.sleepTotal;
    final minutes = prefs.state.sleepMinutes;
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          ProgressRing(
            size: 176,
            thickness: 10,
            color: context.colors.tertiary,
            value: left == null || total == null
                ? minutes / 120
                : left.inSeconds / total.inSeconds,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.bedtime_rounded),
                const SizedBox(height: 4),
                Text(
                  left == null ? '$minutes min' : Fmt.clock(left),
                  style: context.text.headlineMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            left == null
                ? 'Radio fades out over the last minute'
                : 'Stops at ${Fmt.time(DateTime.now().add(left))}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          if (left == null) ...[
            ChoiceChips<int>(
              values: const [15, 30, 45, 60, 90, 120],
              selected: minutes,
              labelOf: (m) => '$m',
              onSelected: (m) =>
                  prefs.save(prefs.state.copyWith(sleepMinutes: m)),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => tuner.setSleep(Duration(minutes: minutes)),
                child: const Text('Start sleep timer'),
              ),
            ),
          ] else
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => tuner.setSleep(null),
                    child: const Text('Cancel'),
                  ),
                ),
                Expanded(
                  child: FilledButton(
                    onPressed: () =>
                        tuner.extendSleep(const Duration(minutes: 10)),
                    child: const Text('10 more min'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Alarms extends StatelessWidget {
  const _Alarms();

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Alarm>>();
    final air = context.watchAir();
    final alarms = [...cubit.items]
      ..sort((a, b) => a.minute.compareTo(b.minute));
    final now = DateTime.now();
    final rings = [for (final a in alarms) ?a.nextRing(now)]..sort();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Alarms'),
        Text(
          rings.isEmpty
              ? 'No alarm is set'
              : 'Next: ${Fmt.weekday(rings.first)} at ${Fmt.time(rings.first)}',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        for (final alarm in alarms)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
              onTap: () => context.push<void>(AlarmFormPage(alarm: alarm)),
              child: Row(
                children: [
                  Expanded(
                    child: Opacity(
                      opacity: alarm.isOn ? 1 : 0.5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(alarm.time, style: context.text.headlineLarge),
                          Text(
                            [
                              alarm.repeatLabel,
                              if (alarm.label.isNotEmpty) alarm.label,
                              air.station(alarm.stationId)?.name ??
                                  'Station removed',
                            ].join(', '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Switch(
                    value: alarm.isOn,
                    onChanged: (v) => cubit.update(alarm.copyWith(isOn: v)),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
