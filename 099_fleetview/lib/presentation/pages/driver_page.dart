import 'package:flutter/services.dart';
import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/driver.dart';
import '../../domain/trip.dart';
import '../../domain/vehicle.dart';
import '../fleet_scope.dart';
import '../widgets/fleet_widgets.dart';
import '../widgets/tone.dart';
import 'driver_form_page.dart';
import 'fleet_page.dart';
import '../widgets/activity_cards.dart';

class DriverPage extends StatelessWidget {
  const DriverPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final driver = fleet.driver(id);
    if (driver == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Driver not found',
        ),
      );
    }
    final now = DateTime.now();
    final score = fleet.scoreOf(id);
    final vehicle = fleet.vehicles.where((v) => v.driverId == id).firstOrNull;
    final trips = fleet.trips.where((t) => t.driverId == id).toList()
      ..sort((a, b) => b.departAt.compareTo(a.departAt));
    final today = trips
        .where(
          (t) => t.departAt.isSameDay(now) && t.status != TripStatus.cancelled,
        )
        .fold(0, (sum, t) => sum + t.driving.inMinutes);
    final events = fleet.safety.where((e) => e.driverId == id).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    final canManage = fleet.can(Permission.manageFleet);
    final limit = fleet.prefs.maxDrivingHours * 60;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Copy phone number',
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: driver.phone));
              if (context.mounted) context.toast('${driver.phone} copied');
            },
            icon: const Icon(Icons.call_outlined),
          ),
          if (canManage)
            IconButton(
              tooltip: 'Edit driver',
              onPressed: () =>
                  context.push<void>(DriverFormPage(driver: driver)),
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            spacing: Gap.lg,
            children: [
              Avatar(driver.name, size: 72),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(driver.name, style: context.text.headlineSmall),
                    Text('Class ${driver.licences.join(', ')}'),
                    Text(
                      'Licence until ${Fmt.date(driver.licenceUntil)}',
                      style: context.text.bodySmall?.copyWith(
                        color: dueColor(
                          context,
                          expiryLevel(driver.licenceUntil, now),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ProgressRing(
                value: score / 100,
                size: 76,
                thickness: 7,
                color: context.tone(scoreColor(score)),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$score', style: context.text.titleLarge),
                    Text('safety', style: context.text.labelSmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Driving today',
                        style: context.text.titleMedium,
                      ),
                    ),
                    Text(
                      '${(today / 60).toStringAsFixed(1)} of '
                      '${fleet.prefs.maxDrivingHours} h',
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
                LinearProgressIndicator(
                  value: (today / limit).clamp(0.0, 1.0),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: context.colors.outlineVariant,
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          Card(
            child: SwitchListTile(
              title: const Text('On leave'),
              subtitle: const Text('Cannot be planned on trips'),
              value: driver.onLeave,
              onChanged: fleet.can(Permission.dispatch)
                  ? (v) {
                      context.read<CollectionCubit<Driver>>().update(
                        driver.copyWith(onLeave: v),
                      );
                      context.audit(
                        v
                            ? 'marked ${driver.name} on leave'
                            : 'brought ${driver.name} back from leave',
                      );
                    }
                  : null,
            ),
          ),
          if (vehicle != null) ...[
            const SectionHeader('Vehicle'),
            Card(child: VehicleRow(vehicle)),
          ],
          const SectionHeader('Safety events'),
          if (events.isEmpty) const Text('Nothing recorded. Good driving.'),
          for (final e in events)
            _EventRow(e, canCoach: fleet.can(Permission.coach)),
          const SectionHeader('Trips'),
          if (trips.isEmpty) const Text('No trips yet.'),
          for (final t in trips.take(5)) TripCard(t),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  const _EventRow(this.event, {required this.canCoach});

  final SafetyEvent event;
  final bool canCoach;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      event.kind.icon,
      color: context.tone(const Color(0xFFD97706)),
    ),
    title: Text(event.kind.label),
    subtitle: Text(
      '${Fmt.dayMonth(event.at)}, ${Fmt.time(event.at)} · '
      '-${Fmt.compact(event.coached ? event.kind.points / 2 : event.kind.points)} points',
    ),
    trailing: event.coached
        ? Pill('Coached', color: context.tone(const Color(0xFF16A34A)))
        : canCoach
        ? TextButton(
            onPressed: () {
              context.read<CollectionCubit<SafetyEvent>>().update(
                event.asCoached(),
              );
              context.audit(
                'coached ${Fleet.read(context).driverName(event.driverId)} '
                'about ${event.kind.label.toLowerCase()}',
                vehicleId: event.vehicleId,
              );
            },
            child: const Text('Mark coached'),
          )
        : null,
  );
}
