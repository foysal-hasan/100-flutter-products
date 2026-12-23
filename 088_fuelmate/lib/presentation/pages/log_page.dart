import 'package:fuelmate/core/core.dart';

import '../../domain/costs.dart';
import '../../domain/fuel.dart';
import '../../domain/service.dart';
import '../../domain/trip.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/add_button.dart';
import '../widgets/log_entry.dart';
import '../widgets/vehicle_scaffold.dart';

enum _Kind {
  all('All'),
  fuel('Fuel'),
  expenses('Expenses'),
  service('Service'),
  trips('Trips');

  const _Kind(this.label);

  final String label;

  bool matches(LogEntry entry) => switch (this) {
    all => true,
    fuel => entry.item is FillUp,
    expenses => entry.item is Expense,
    service => entry.item is ServiceRecord,
    trips => entry.item is Trip,
  };
}

/// Everything that happened to the vehicle, by month.
class LogPage extends StatefulWidget {
  const LogPage({super.key});

  @override
  State<LogPage> createState() => _LogPageState();
}

class _LogPageState extends State<LogPage> {
  final _search = TextEditingController();
  _Kind _kind = _Kind.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _kind = _Kind.all;
  });

  @override
  Widget build(BuildContext context) => VehicleScaffold(
    fab: (vehicle) => AddButton(vehicle: vehicle, heroTag: 'log_add'),
    builder: (context, view) {
      final query = _search.text.trim().toLowerCase();
      final entries = LogEntry.of(
        view,
      ).where((e) => _kind.matches(e) && e.keywords.contains(query)).toList();
      final months = <DateTime, List<LogEntry>>{};
      for (final entry in entries) {
        months
            .putIfAbsent(DateTime(entry.date.year, entry.date.month), () => [])
            .add(entry);
      }
      return CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            sliver: SliverToBoxAdapter(
              child: SearchField(
                controller: _search,
                hint: 'Station, workshop or place',
                onChanged: (_) => setState(() {}),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: ChoiceChips<_Kind>(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              values: _Kind.values,
              selected: _kind,
              labelOf: (kind) => kind.label,
              onSelected: (kind) => setState(() => _kind = kind),
            ),
          ),
          if (entries.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nothing found',
                message: 'No entries match this search.',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            ),
          for (final MapEntry(key: month, value: items) in months.entries) ...[
            SliverToBoxAdapter(
              child: _MonthHeader(month: month, entries: items, view: view),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(
                child: LogCard(entries: items, view: view),
              ),
            ),
          ],
          const SliverPadding(padding: EdgeInsets.only(bottom: 96)),
        ],
      );
    },
  );
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.month,
    required this.entries,
    required this.view,
  });

  final DateTime month;
  final List<LogEntry> entries;
  final VehicleView view;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
    child: Row(
      children: [
        Expanded(
          child: Text(
            Fmt.pattern('MMMM y', month),
            style: context.text.titleMedium,
          ),
        ),
        Text(
          context.prefs.money(entries.fold<int>(0, (sum, e) => sum + e.cents)),
          style: context.text.titleMedium,
        ),
      ],
    ),
  );
}
