import 'package:lingoleap/core/core.dart';

import '../../domain/session.dart';
import '../widgets/session_tile.dart';

/// Every finished session, grouped by day.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  SessionKind? _kind;

  String _dayLabel(DateTime day) {
    final now = DateTime.now();
    if (day.isSameDay(now)) return 'Today';
    if (day.isSameDay(DateTime(now.year, now.month, now.day - 1))) {
      return 'Yesterday';
    }
    return Fmt.weekday(day);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('History')),
    body: CollectionView<SessionRecord>(
      empty: const EmptyState(
        icon: Icons.history_rounded,
        title: 'No sessions yet',
        message: 'Finish a lesson and it will be listed here.',
      ),
      builder: (context, all) {
        final records =
            all.where((r) => _kind == null || r.kind == _kind).toList()
              ..sort((a, b) => b.at.compareTo(a.at));
        final days = <DateTime, List<SessionRecord>>{};
        for (final record in records) {
          days.putIfAbsent(record.at.dateOnly, () => []).add(record);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            ChoiceChips<SessionKind?>(
              values: const [null, ...SessionKind.values],
              selected: _kind,
              labelOf: (k) => k?.label ?? 'All',
              onSelected: (k) => setState(() => _kind = k),
            ),
            if (records.isEmpty)
              EmptyState(
                icon: Icons.filter_alt_off_rounded,
                title: 'None of this kind',
                actionLabel: 'Clear filters',
                onAction: () => setState(() => _kind = null),
              ),
            for (final MapEntry(key: day, value: sessions) in days.entries) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _dayLabel(day),
                        style: context.text.titleMedium,
                      ),
                    ),
                    Text(
                      '${sessions.fold(0, (sum, r) => sum + r.xp)} XP',
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Card(
                child: Column(
                  children: [
                    for (final record in sessions) SessionTile(record: record),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}
