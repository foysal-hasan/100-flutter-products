import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/alarm.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import '../widgets/ticking.dart';
import 'alarm_form_page.dart';

class AlarmsPage extends StatelessWidget {
  const AlarmsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Alarms'),
      actions: [
        IconButton(
          tooltip: 'Add alarm',
          onPressed: () => context.push<void>(const AlarmFormPage()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: Ticking(
      builder: (context, utc) => CollectionView<Alarm>(
        empty: EmptyState(
          icon: Icons.alarm_add_rounded,
          title: 'No alarms',
          message: 'Set an alarm on any city\'s clock, not only yours.',
          actionLabel: 'Add alarm',
          onAction: () => context.push<void>(const AlarmFormPage()),
        ),
        builder: (context, items) {
          DateTime next(Alarm a) => a.nextRing(catalogCity(a.cityId), utc);
          final alarms = [...items]
            ..sort(
              (a, b) =>
                  (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
            );
          final active = alarms.where((a) => a.isEnabled).toList()
            ..sort((a, b) => next(a).compareTo(next(b)));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              _NextAlarm(
                alarm: active.firstOrNull,
                ring: active.isEmpty ? null : next(active.first),
                utc: utc,
              ),
              const SizedBox(height: 16),
              for (final alarm in alarms)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _AlarmCard(
                    key: ValueKey(alarm.id),
                    alarm: alarm,
                    ring: next(alarm),
                    utc: utc,
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'Alarms ring while WorldClock is open. Swipe an alarm to '
                'delete it.',
                textAlign: TextAlign.center,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _NextAlarm extends StatelessWidget {
  const _NextAlarm({
    required this.alarm,
    required this.ring,
    required this.utc,
  });

  final Alarm? alarm;
  final DateTime? ring;
  final DateTime utc;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFF16202F),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        Icon(
          alarm == null ? Icons.alarm_off_rounded : Icons.alarm_rounded,
          color: context.colors.tertiary,
          size: 30,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                alarm == null
                    ? 'All alarms are off'
                    : 'Rings ${untilLabel(utc, ring!)}',
                style: context.text.titleLarge?.copyWith(color: Colors.white),
              ),
              Text(
                alarm == null
                    ? 'Turn one on to see it here.'
                    : '${alarm!.label}, '
                          '${context.prefs.clock(context.prefs.home.timeAt(ring!))}'
                          ' your time',
                style: context.text.bodyMedium?.copyWith(
                  color: const Color(0xFFAFBBCB),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _AlarmCard extends StatelessWidget {
  const _AlarmCard({
    super.key,
    required this.alarm,
    required this.ring,
    required this.utc,
  });

  final Alarm alarm;
  final DateTime ring;
  final DateTime utc;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final city = catalogCity(alarm.cityId);
    final muted = context.colors.onSurfaceVariant;
    final isHome = city.id == prefs.home.id;
    return Dismissible(
      key: ValueKey('dismiss-${alarm.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) =>
          context.removeWithUndo<Alarm>(alarm, '${alarm.label} deleted'),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: context.colors.error,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: context.colors.onError,
        ),
      ),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        onTap: () => context.push<void>(AlarmFormPage(alarm: alarm)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prefs.minuteOfDay(alarm.hour * 60 + alarm.minute),
                    style: context.text.headlineMedium?.copyWith(
                      color: alarm.isEnabled ? null : muted,
                    ),
                  ),
                  Text(
                    '${alarm.label}, ${weekdaysLabel(alarm.weekdays)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isHome
                        ? '${city.name}, your clock'
                        : '${city.name} time, '
                              '${prefs.clock(prefs.home.timeAt(ring))} for you',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            Switch(
              value: alarm.isEnabled,
              onChanged: (on) {
                context.read<CollectionCubit<Alarm>>().update(
                  alarm.copyWith(isEnabled: on),
                );
                if (on) context.toast('Rings ${untilLabel(utc, ring)}');
              },
            ),
          ],
        ),
      ),
    );
  }
}
