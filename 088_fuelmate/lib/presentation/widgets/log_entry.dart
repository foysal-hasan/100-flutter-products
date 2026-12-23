import 'package:fuelmate/core/core.dart';

import '../../domain/costs.dart';
import '../../domain/fuel.dart';
import '../../domain/service.dart';
import '../../domain/trip.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../pages/expense_form_page.dart';
import '../pages/fill_page.dart';
import '../pages/record_page.dart';
import '../pages/trip_form_page.dart';
import 'common.dart';

/// Anything that appears on the vehicle timeline.
class LogEntry {
  LogEntry.fill(FillUp fill) : this._(fill, fill.date);
  LogEntry.expense(Expense expense) : this._(expense, expense.date);
  LogEntry.record(ServiceRecord record) : this._(record, record.date);
  LogEntry.trip(Trip trip) : this._(trip, trip.date);

  LogEntry._(this.item, this.date);

  final Entity item;
  final DateTime date;

  /// Newest first.
  static List<LogEntry> of(VehicleView view) => [
    for (final f in view.fills) LogEntry.fill(f),
    for (final e in view.expenses) LogEntry.expense(e),
    for (final r in view.records) LogEntry.record(r),
    for (final t in view.trips) LogEntry.trip(t),
  ]..sort((a, b) => b.date.compareTo(a.date));

  /// Text matched by the search field.
  String get keywords => switch (item) {
    FillUp(:final station, :final notes) => '$station $notes fuel fill-up',
    Expense(:final category, :final note) => '${category.label} $note',
    ServiceRecord(:final title, :final workshop) => '$title $workshop service',
    Trip(:final from, :final to, :final notes) => '$from $to $notes trip',
    _ => '',
  }.toLowerCase();

  int get cents => switch (item) {
    FillUp(:final totalCents) => totalCents,
    Expense(:final cents) => cents,
    ServiceRecord(:final cents) => cents,
    _ => 0,
  };
}

class LogTile extends StatelessWidget {
  const LogTile({super.key, required this.entry, required this.view});

  final LogEntry entry;
  final VehicleView view;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final fuel = view.vehicle.fuel;
    final (icon, color, title, subtitle, page) = switch (entry.item) {
      final FillUp f => (
        fuel.isElectric
            ? Icons.ev_station_rounded
            : Icons.local_gas_station_rounded,
        categoryColor(CostCategory.fuel),
        f.station,
        '${prefs.units.volume(f.amount, fuel)}${f.isFull ? '' : ', partial'}',
        FillPage(fillId: f.id) as Widget,
      ),
      final Expense e => (
        categoryIcon(e.category),
        categoryColor(e.category),
        e.category.label,
        e.note,
        ExpenseFormPage(vehicleId: e.vehicleId, expense: e),
      ),
      final ServiceRecord r => (
        Icons.build_rounded,
        categoryColor(CostCategory.service),
        r.title,
        r.workshop,
        RecordPage(recordId: r.id),
      ),
      final Trip t => (
        Icons.route_rounded,
        const Color(0xFF52525B),
        '${t.from} to ${t.to}',
        t.purpose.label,
        TripFormPage(vehicleId: t.vehicleId, trip: t),
      ),
      _ => throw StateError('Unknown log entry'),
    };
    final trip = entry.item is Trip ? entry.item as Trip : null;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: IconBadge(icon: icon, color: color),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [
          Fmt.dayMonth(entry.date),
          if (subtitle.isNotEmpty) subtitle,
        ].join(', '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        trip == null ? prefs.money(entry.cents) : prefs.units.distance(trip.km),
        style: context.text.titleSmall,
      ),
      onTap: () => context.push<void>(page),
    );
  }
}

/// Bordered list of log entries.
class LogCard extends StatelessWidget {
  const LogCard({super.key, required this.entries, required this.view});

  final List<LogEntry> entries;
  final VehicleView view;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, entry) in entries.indexed) ...[
          if (i > 0) const Divider(indent: 70),
          LogTile(entry: entry, view: view),
        ],
      ],
    ),
  );
}
