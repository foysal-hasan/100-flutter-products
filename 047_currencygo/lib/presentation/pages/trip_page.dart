import 'package:flutter/services.dart';
import 'package:currencygo/core/core.dart';

import '../../domain/currency.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';
import '../widgets/bits.dart';
import '../widgets/budget_card.dart';
import '../widgets/spend_row.dart';
import 'cash_page.dart';
import 'cheat_sheet_page.dart';
import 'spend_form_page.dart';
import 'spends_page.dart';
import 'trip_form_page.dart';

class TripPage extends StatelessWidget {
  const TripPage({super.key, required this.tripId});

  final String tripId;

  Future<void> _delete(BuildContext context, TripReport report) async {
    final trips = context.read<CollectionCubit<Trip>>();
    final spends = context.read<CollectionCubit<Spend>>();
    final cash = context.read<CollectionCubit<CashTopUp>>();
    final navigator = Navigator.of(context);
    final confirmed = await context.confirm(
      title: 'Delete ${report.trip.name}?',
      message: 'Its ${report.spends.length} spends and cash records go too.',
      action: 'Delete',
    );
    if (!confirmed) return;
    navigator.pop();
    for (final s in report.spends) {
      await spends.remove(s.id);
    }
    for (final c in cash.items.where((c) => c.tripId == tripId).toList()) {
      await cash.remove(c.id);
    }
    await trips.remove(tripId);
  }

  Future<void> _export(BuildContext context, TripReport report) async {
    await Clipboard.setData(
      ClipboardData(text: tripCsv(report, context.paidWithLabel)),
    );
    if (context.mounted) context.toast('CSV copied to the clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final trip = context.watch<CollectionCubit<Trip>>().byId(tripId);
    if (trip == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.luggage_outlined,
          title: 'This trip was deleted',
        ),
      );
    }
    final home = context.watchHome();
    final report = TripReport(
      trip,
      context.watch<CollectionCubit<Spend>>().items,
      DateTime.now(),
    );
    final pockets = CashPocket.of(
      context.watch<CollectionCubit<CashTopUp>>().items.where(
        (c) => c.tripId == tripId,
      ),
      report.spends,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(trip.name),
        actions: [
          PopupMenuButton<VoidCallback>(
            tooltip: 'Trip options',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () => context.push<void>(TripFormPage(existing: trip)),
                child: const Text('Edit trip'),
              ),
              if (report.spends.isNotEmpty)
                PopupMenuItem(
                  value: () => _export(context, report),
                  child: const Text('Copy spends as CSV'),
                ),
              PopupMenuItem(
                value: () => _delete(context, report),
                child: const Text('Delete trip'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_spend',
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        onPressed: () => context.push<void>(SpendFormPage(trip: trip)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add spend'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
        children: [
          BudgetCard(report: report, home: home),
          const SizedBox(height: Gap.md),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: _Shortcut(
                  icon: Icons.payments_outlined,
                  title: pockets.isEmpty
                      ? 'No cash yet'
                      : pockets
                            .map(
                              (p) =>
                                  context.currency(p.code)?.format(p.left) ??
                                  p.code,
                            )
                            .join(', '),
                  label: 'Cash on hand',
                  onTap: () => context.push<void>(CashPage(trip: trip)),
                ),
              ),
              Expanded(
                child: _Shortcut(
                  icon: Icons.style_outlined,
                  title: 'Cheat sheet',
                  label: 'Prices and tipping',
                  onTap: () => context.push<void>(
                    CheatSheetPage(local: trip.code, home: home.id),
                  ),
                ),
              ),
            ],
          ),
          if (report.spends.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'Nothing spent yet',
                message: 'Log flights and hotels before you leave, too.',
              ),
            )
          else ...[
            const SectionHeader('By category'),
            AppCard(
              child: _Categories(report: report, home: home),
            ),
            const SectionHeader('Last seven days'),
            AppCard(
              child: BarChart(
                height: 150,
                highlight: 6,
                format: (v) => v == 0 ? '' : Fmt.compact(v.round()),
                points: [
                  for (final (day, usd) in report.daily(7))
                    ChartPoint(Fmt.pattern('E', day), usd * home.rate),
                ],
              ),
            ),
            SectionHeader(
              'Recent spends',
              actionLabel: 'See all ${report.spends.length}',
              onAction: () => context.push<void>(SpendsPage(trip: trip)),
            ),
            for (final s in report.spends.take(4))
              SpendRow(spend: s, trip: trip),
          ],
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.title,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.colors.primary),
        const SizedBox(height: 10),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleMedium,
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

class _Categories extends StatelessWidget {
  const _Categories({required this.report, required this.home});

  final TripReport report;
  final Currency home;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      DonutChart(
        size: 112,
        thickness: 16,
        points: [
          for (final e in report.byCategory.entries)
            ChartPoint(e.key.label, e.value, color: e.key.color),
        ],
        center: IconBadge(
          report.byCategory.keys.first.icon,
          color: report.byCategory.keys.first.color,
          size: 40,
        ),
      ),
      const SizedBox(width: 18),
      Expanded(
        child: Column(
          children: [
            for (final e in report.byCategory.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  spacing: 8,
                  children: [
                    Icon(Icons.circle, size: 10, color: e.key.color),
                    Expanded(
                      child: Text(
                        e.key.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(home.ofUsd(e.value), style: context.text.titleSmall),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
