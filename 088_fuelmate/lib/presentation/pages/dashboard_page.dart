import 'package:fuelmate/core/core.dart';

import '../../domain/costs.dart';
import '../../domain/service.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/add_button.dart';
import '../widgets/common.dart';
import '../widgets/fuel_gauge.dart';
import '../widgets/log_entry.dart';
import '../widgets/service_label.dart';
import '../widgets/vehicle_scaffold.dart';
import 'inbox_page.dart';
import 'stations_page.dart';
import 'trips_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) => VehicleScaffold(
    actions: const [InboxButton()],
    fab: (vehicle) => AddButton(vehicle: vehicle, heroTag: 'dash_add'),
    builder: (context, view) {
      final units = context.prefs.units;
      final average = view.average;
      final next = view.services.firstOrNull;
      final entries = LogEntry.of(view).take(4).toList();
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        children: [
          FuelGauge(
            per100: average,
            range: view.range,
            fullRange: average == null
                ? null
                : (view.vehicle.capacity / average * 100).round(),
            odometer: view.odometer,
            fuel: view.vehicle.fuel,
            units: units,
          ),
          const SizedBox(height: 12),
          _BudgetCard(view: view),
          if (next != null) ...[
            const SizedBox(height: 12),
            _NextService(status: next),
          ],
          const SizedBox(height: 12),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: _Shortcut(
                  icon: Icons.route_rounded,
                  label: 'Trips',
                  value: '${view.trips.length} logged',
                  onTap: () => context.push<void>(const TripsPage()),
                ),
              ),
              Expanded(
                child: _Shortcut(
                  icon: Icons.price_check_rounded,
                  label: view.vehicle.fuel.isElectric ? 'Chargers' : 'Stations',
                  value: 'Compare prices',
                  onTap: () => context.push<void>(const StationsPage()),
                ),
              ),
            ],
          ),
          SectionHeader(
            'Latest',
            actionLabel: 'See all',
            onAction: () => AppShell.goTo(context, 1),
          ),
          if (entries.isEmpty)
            Text(
              'Log your first fill-up to get going.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            )
          else
            LogCard(entries: entries, view: view),
        ],
      );
    },
  );
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.view});

  final VehicleView view;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final spent = view.spentThisMonth;
    final budget = prefs.budgetCents;
    final level = budgetLevel(spent, budget);
    final tone = switch (level) {
      BudgetLevel.over => context.colors.error,
      BudgetLevel.close => readable(context, warnColor),
      _ => readable(context, goodColor),
    };
    final perKm = view.centsPerKm;
    return AppCard(
      onTap: () => AppShell.goTo(context, 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spent in ${Fmt.pattern('MMMM', view.now)}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(prefs.money(spent), style: context.text.headlineSmall),
                  ],
                ),
              ),
              if (perKm != null)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'All-in per ${prefs.units.distanceUnit}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      prefs.money(prefs.units.distanceToKm(1) * perKm),
                      style: context.text.headlineSmall,
                    ),
                  ],
                ),
            ],
          ),
          if (budget != null && level != BudgetLevel.none) ...[
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: (spent / budget).clamp(0.0, 1.0),
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
              color: tone,
              backgroundColor: tone.withValues(alpha: 0.14),
            ),
            const SizedBox(height: 6),
            Text(
              level == BudgetLevel.over
                  ? '${prefs.money(spent - budget)} over your budget'
                  : '${prefs.money(budget - spent)} left of '
                        '${prefs.money(budget, decimals: 0)}',
              style: context.text.bodySmall?.copyWith(color: tone),
            ),
          ],
        ],
      ),
    );
  }
}

class _NextService extends StatelessWidget {
  const _NextService({required this.status});

  final ServiceStatus status;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => AppShell.goTo(context, 2),
    child: Row(
      children: [
        IconBadge(
          icon: Icons.build_rounded,
          color: urgencyColor(context, status.urgency),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(status.task.title, style: context.text.titleMedium),
              Text(
                serviceLabel(status, context.prefs.units),
                style: context.text.bodyMedium?.copyWith(
                  color: urgencyColor(context, status.urgency),
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        Icon(icon, color: context.colors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: context.text.titleSmall),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
