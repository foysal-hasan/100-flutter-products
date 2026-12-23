import 'package:invoicely/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/estimate.dart';
import '../../domain/money.dart';
import '../books.dart';
import '../widgets/event_tile.dart';
import '../widgets/kit.dart';

enum _Kind {
  all('Everything'),
  payments('Payments'),
  sent('Sent'),
  late('Late and reminders');

  const _Kind(this.label);

  final String label;

  bool shows(EventKind kind) => switch (this) {
    all => true,
    payments => kind == EventKind.payment,
    sent => kind == EventKind.sent || kind == EventKind.accepted,
    late => kind == EventKind.overdue || kind == EventKind.reminder,
  };
}

/// Full history of the business, grouped by month.
class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  _Kind _kind = _Kind.all;

  @override
  Widget build(BuildContext context) {
    final months = <DateTime, List<BillingEvent>>{};
    for (final event in activityFeed(
      context.watchInvoices(),
      context.watchAll<Estimate>(),
    )) {
      if (_kind.shows(event.kind)) {
        months.putIfAbsent(monthOf(event.date), () => []).add(event);
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ChoiceChips<_Kind>(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            values: _Kind.values,
            selected: _kind,
            labelOf: (k) => k.label,
            onSelected: (k) => setState(() => _kind = k),
          ),
          Expanded(
            child: months.isEmpty
                ? EmptyState(
                    icon: Icons.history_rounded,
                    title: 'Nothing here yet',
                    actionLabel: _kind == _Kind.all ? null : 'Show everything',
                    onAction: () => setState(() => _kind = _Kind.all),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                    children: [
                      for (final MapEntry(:key, :value) in months.entries) ...[
                        SectionHeader(
                          Fmt.pattern('MMMM y', key),
                          padding: const EdgeInsets.fromLTRB(0, 14, 0, 10),
                        ),
                        ListCard(
                          indent: 68,
                          children: [
                            for (final event in value) EventTile(event: event),
                          ],
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
