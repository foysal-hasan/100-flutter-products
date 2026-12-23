import 'package:parkspot/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import '../../domain/session.dart';
import '../../domain/vehicle.dart';
import 'insights_page.dart';
import 'receipt_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final _search = TextEditingController();
  String? _plate;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _plate = null;
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('History')),
    body: CollectionView<ParkingSession>(
      builder: (context, all) {
        final done = all.where((s) => !s.isActive).toList();
        if (done.isEmpty) {
          return const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No visits yet',
            message: 'Receipts appear here when you end a session.',
          );
        }
        final vehicles = context.watch<CollectionCubit<Vehicle>>().items;
        final names = {for (final v in vehicles) v.plate: v.name};
        final query = _search.text.trim().toLowerCase();
        final shown =
            done
                .where(
                  (s) =>
                      (_plate == null || s.plate == _plate) &&
                      '${s.lotName} ${s.plate}'.toLowerCase().contains(query),
                )
                .toList()
              ..sort((a, b) => b.start.compareTo(a.start));
        final months = <DateTime, List<ParkingSession>>{};
        for (final s in shown) {
          months
              .putIfAbsent(DateTime(s.start.year, s.start.month), () => [])
              .add(s);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _SpendCard(sessions: done),
            const SizedBox(height: 14),
            SearchField(
              controller: _search,
              hint: 'Car park or plate',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            ChoiceChips<String?>(
              values: [null, ...names.keys],
              selected: _plate,
              labelOf: (plate) => names[plate] ?? 'All vehicles',
              onSelected: (plate) => setState(() => _plate = plate),
            ),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No visits match',
                actionLabel: 'Clear filters',
                onAction: _clear,
              ),
            for (final MapEntry(key: month, value: visits)
                in months.entries) ...[
              Padding(
                padding: const EdgeInsets.only(top: 22, bottom: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        Fmt.pattern('MMMM y', month),
                        style: context.text.titleMedium,
                      ),
                    ),
                    Text(
                      money(ParkingInsights.of(visits).spentCents),
                      style: context.text.titleMedium,
                    ),
                  ],
                ),
              ),
              Card(
                child: Column(
                  children: [
                    for (final (i, visit) in visits.indexed) ...[
                      if (i > 0) const Divider(indent: 72),
                      _VisitTile(session: visit),
                    ],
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

class _SpendCard extends StatelessWidget {
  const _SpendCard({required this.sessions});

  final List<ParkingSession> sessions;

  @override
  Widget build(BuildContext context) {
    final months = monthlySpend(sessions, DateTime.now());
    return AppCard(
      onTap: () => context.push<void>(const InsightsPage()),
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
                      'Spent in ${Fmt.pattern('MMMM', months.last.$1)}',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      money(months.last.$2),
                      style: context.text.headlineMedium,
                    ),
                  ],
                ),
              ),
              Text(
                'Insights',
                style: context.text.labelLarge?.copyWith(
                  color: context.colors.primary,
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: context.colors.primary),
            ],
          ),
          const SizedBox(height: 10),
          BarChart(
            height: 96,
            highlight: months.length - 1,
            points: [
              for (final (month, cents) in months)
                ChartPoint(Fmt.pattern('MMM', month), cents / 100),
            ],
          ),
        ],
      ),
    );
  }
}

class _VisitTile extends StatelessWidget {
  const _VisitTile({required this.session});

  final ParkingSession session;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${session.start.day}',
        style: context.text.titleMedium?.copyWith(
          color: context.colors.primary,
        ),
      ),
    ),
    title: Text(session.lotName),
    subtitle: Text(
      '${spanLabel(session.durationAt(session.end!))}, bay '
      '${ParkingLot.bayLabel(session.bay)}',
    ),
    trailing: Text(
      session.hasPass ? 'Pass' : money(session.priceAt(session.end!)),
      style: context.text.titleSmall,
    ),
    onTap: () => context.push<void>(ReceiptPage(sessionId: session.id)),
  );
}
