import 'package:flutter/services.dart';
import 'package:fleetview/core/core.dart';

import '../../domain/costs.dart';
import '../fleet_scope.dart';
import '../widgets/fleet_widgets.dart';
import 'audit_page.dart';
import 'fuel_page.dart';
import 'vehicle_page.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  int _months = 6;

  static const _repairs = Color(0xFF0EA5E9);

  @override
  Widget build(BuildContext context) {
    final fleet = Fleet.watch(context);
    final report = CostReport(
      fuel: fleet.fuel,
      orders: fleet.orders,
      trips: fleet.trips,
      now: DateTime.now(),
      months: _months,
    );
    final vehicles = [...fleet.vehicles]
      ..sort((a, b) => report.costOf(b.id).compareTo(report.costOf(a.id)));
    final top = vehicles.isEmpty ? 0 : report.costOf(vehicles.first.id);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: report.toCsv(fleet.vehicles)),
              );
              if (context.mounted) context.toast('Costs copied as CSV');
            },
            icon: const Icon(Icons.file_download_outlined),
          ),
          IconButton(
            tooltip: 'Audit trail',
            onPressed: () => context.push<void>(const AuditPage()),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          ChoiceChips<int>(
            values: const [3, 6, 12],
            selected: _months,
            labelOf: (m) => '$m months',
            onSelected: (m) => setState(() => _months = m),
          ),
          const SizedBox(height: Gap.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Running costs', style: context.text.bodyMedium),
                Text(money(report.total), style: context.text.displaySmall),
                const SizedBox(height: Gap.lg),
                _StackedBars(report.monthly, _repairs),
                const SizedBox(height: Gap.md),
                InfoRow('Fuel', money(report.fuelCents)),
                InfoRow('Workshop', money(report.repairCents)),
              ],
            ),
          ),
          const SizedBox(height: Gap.sm),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Delivered on time',
                  value: report.onTime == null
                      ? '-'
                      : Fmt.percent(report.onTime!),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Trips delivered',
                  value: '${report.delivered.length}',
                ),
              ),
            ],
          ),
          SectionHeader(
            'Cost by vehicle',
            actionLabel: 'All fuel',
            onAction: () => context.push<void>(const FuelPage()),
          ),
          Card(
            child: Column(
              children: [
                for (final v in vehicles)
                  InkWell(
                    onTap: () => context.push<void>(VehiclePage(id: v.id)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Column(
                        spacing: 8,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  v.name,
                                  style: context.text.titleSmall,
                                ),
                              ),
                              Text(
                                report.centsPerKm(v.id) == null
                                    ? ''
                                    : '${money(report.centsPerKm(v.id)!.round())}/km',
                                style: context.text.bodySmall?.copyWith(
                                  color: context.colors.onSurfaceVariant,
                                ),
                              ),
                              SizedBox(
                                width: 92,
                                child: Text(
                                  money(report.costOf(v.id)),
                                  textAlign: TextAlign.end,
                                  style: context.text.titleSmall,
                                ),
                              ),
                            ],
                          ),
                          LinearProgressIndicator(
                            value: top == 0 ? 0 : report.costOf(v.id) / top,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(3),
                            backgroundColor: context.colors.outlineVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Monthly fuel with workshop costs on top.
class _StackedBars extends StatelessWidget {
  const _StackedBars(this.months, this.repairColor);

  final List<(DateTime, int, int)> months;
  final Color repairColor;

  @override
  Widget build(BuildContext context) {
    final max = months.fold(1, (m, e) => e.$2 + e.$3 > m ? e.$2 + e.$3 : m);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.md,
      children: [
        Row(
          spacing: Gap.lg,
          children: [
            _Key(context.colors.primary, 'Fuel'),
            _Key(repairColor, 'Workshop'),
          ],
        ),
        SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (month, fuel, repairs) in months)
                Expanded(
                  child: Semantics(
                    label:
                        '${Fmt.pattern('MMMM', month)}: fuel ${money(fuel)}, '
                        'workshop ${money(repairs)}',
                    excludeSemantics: true,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: repairs / max * 124,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: repairColor,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          height: fuel / max * 124,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          color: context.colors.primary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          Fmt.pattern(
                            months.length > 6 ? 'MMMMM' : 'MMM',
                            month,
                          ),
                          style: context.text.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key(this.color, this.label);

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Container(width: 10, height: 10, color: color),
      Text(label, style: context.text.labelMedium),
    ],
  );
}
