import 'package:fleetview/core/core.dart';

import '../../domain/audit.dart';
import '../../domain/vehicle.dart';
import '../fleet_scope.dart';
import '../pages/audit_page.dart';
import 'fleet_widgets.dart';

/// Usual driver. Only drivers with the right licence and no other vehicle are
/// offered.
class DriverPicker extends StatelessWidget {
  const DriverPicker(this.vehicle, {super.key});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final taken = {
      for (final v in fleet.vehicles)
        if (v.id != vehicle.id) v.driverId,
    };
    final options = fleet.drivers.where(
      (d) =>
          d.id == vehicle.driverId ||
          (!taken.contains(d.id) && d.licences.contains(vehicle.kind.licence)),
    );
    return DropdownButtonFormField<String>(
      key: ValueKey('driver_${vehicle.driverId}'),
      isExpanded: true,
      initialValue: options.any((d) => d.id == vehicle.driverId)
          ? vehicle.driverId
          : '',
      decoration: InputDecoration(
        helperText: 'Needs class ${vehicle.kind.licence} and no other vehicle',
      ),
      items: [
        const DropdownMenuItem(value: '', child: Text('No driver')),
        for (final d in options)
          DropdownMenuItem(value: d.id, child: Text(d.name)),
      ],
      onChanged: fleet.can(Permission.dispatch)
          ? (id) => context.saveVehicle(
              vehicle.copyWith(driverId: id),
              vehicle,
              id!.isEmpty
                  ? 'removed the driver of ${vehicle.name}'
                  : 'assigned ${fleet.driverName(id)} to ${vehicle.name}',
            )
          : null,
    );
  }
}

/// Service interval and last safety check.
class ConditionCard extends StatelessWidget {
  const ConditionCard(this.vehicle, {super.key});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final now = DateTime.now();
    final color = dueColor(context, vehicle.serviceLevel(now));
    final days = vehicle.daysToService(now);
    final checks =
        fleet.inspections.where((i) => i.vehicleId == vehicle.id).toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    final last = checks.firstOrNull;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Next service', style: context.text.titleMedium),
              ),
              Text(
                vehicle.kmToService < 0
                    ? '${fleet.distance(-vehicle.kmToService)} overdue'
                    : days < 0
                    ? '${-days} days overdue'
                    : fleet.distance(vehicle.kmToService),
                style: context.text.titleSmall?.copyWith(color: color),
              ),
            ],
          ),
          LinearProgressIndicator(
            value: vehicle.serviceUsed(now),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
            color: color,
            backgroundColor: color.withValues(alpha: 0.16),
          ),
          Text(
            'Every ${fleet.distance(vehicle.serviceKm)} or '
            '${vehicle.serviceMonths} months, by '
            '${Fmt.date(vehicle.serviceBy)} at the latest',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const Divider(height: 14),
          Row(
            spacing: 8,
            children: [
              Icon(
                last == null
                    ? Icons.help_outline_rounded
                    : last.failed.isEmpty
                    ? Icons.verified_outlined
                    : Icons.report_outlined,
                size: 20,
                color: last == null
                    ? context.colors.onSurfaceVariant
                    : dueColor(
                        context,
                        last.failed.isEmpty
                            ? DueLevel.fine
                            : last.grounds
                            ? DueLevel.overdue
                            : DueLevel.soon,
                      ),
              ),
              Expanded(
                child: Text(
                  last == null
                      ? 'No safety check recorded'
                      : last.failed.isEmpty
                      ? 'Check passed ${Fmt.ago(last.at)} by ${last.by}'
                      : '${last.failed.length} failed ${Fmt.ago(last.at)}: '
                            '${last.failed.map((i) => i.label).join(', ')}',
                  style: context.text.bodyMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Document expiry dates with renewal.
class PapersCard extends StatelessWidget {
  const PapersCard(this.vehicle, {super.key});

  final Vehicle vehicle;

  Future<void> _renew(BuildContext context, Paper paper, DateTime old) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      helpText: '${paper.label.toUpperCase()} VALID UNTIL',
      initialDate: DateTime(now.year + 1, now.month, now.day),
      firstDate: now,
      lastDate: DateTime(now.year + 10),
    );
    if (date == null || !context.mounted) return;
    context.saveVehicle(
      vehicle.copyWith(papers: {...vehicle.papers, paper: date}),
      vehicle,
      'renewed the ${paper.label.toLowerCase()} of ${vehicle.name}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final canEdit = Fleet.watch(context).can(Permission.manageFleet);
    final now = DateTime.now();
    return Card(
      child: Column(
        children: [
          for (final (i, MapEntry(key: paper, value: until))
              in vehicle.papers.entries.indexed) ...[
            if (i > 0) const Divider(indent: 16),
            () {
              final level = expiryLevel(until, now);
              return ListTile(
                title: Text(paper.label),
                subtitle: Text(
                  '${level == DueLevel.overdue ? 'Expired' : 'Valid until'} '
                  '${Fmt.date(until)}',
                  style: TextStyle(
                    color: level == DueLevel.fine
                        ? null
                        : dueColor(context, level),
                  ),
                ),
                trailing: canEdit
                    ? TextButton(
                        onPressed: () => _renew(context, paper, until),
                        child: const Text('Renew'),
                      )
                    : null,
              );
            }(),
          ],
        ],
      ),
    );
  }
}

/// Last changes of one vehicle.
class VehicleAudit extends StatelessWidget {
  const VehicleAudit(this.vehicleId, {super.key});

  final String vehicleId;

  @override
  Widget build(BuildContext context) {
    final entries =
        context
            .watch<CollectionCubit<AuditEntry>>()
            .items
            .where((e) => e.vehicleId == vehicleId)
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    if (entries.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        SectionHeader(
          'Audit trail',
          actionLabel: 'See all',
          onAction: () => context.push<void>(AuditPage(vehicleId: vehicleId)),
        ),
        for (final e in entries.take(3)) AuditRow(e),
      ],
    );
  }
}
