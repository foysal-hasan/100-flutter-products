import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import '../../domain/session.dart';
import '../../domain/wallet.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/busy_chart.dart';
import '../widgets/city_plan.dart';
import '../widgets/common.dart';
import '../widgets/level_plan.dart';
import '../widgets/reviews_section.dart';
import '../widgets/start_sheet.dart';
import 'booking_form_page.dart';
import 'pass_page.dart';
import 'session_page.dart';

class LotPage extends StatefulWidget {
  const LotPage({super.key, required this.lotId});

  final String lotId;

  @override
  State<LotPage> createState() => _LotPageState();
}

class _LotPageState extends State<LotPage> {
  int? _bay;

  Future<void> _park(ParkingLot lot) async {
    final session = await context.sheet<ParkingSession>(
      (_) => StartSheet(lot: lot, bay: _bay),
    );
    if (session == null || !mounted) return;
    setState(() => _bay = null);
    context.push<void>(SessionPage(sessionId: session.id));
  }

  @override
  Widget build(BuildContext context) {
    final lot = context.select(
      (CollectionCubit<ParkingLot> c) =>
          c.state.items.where((l) => l.id == widget.lotId).firstOrNull,
    );
    if (lot == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.wrong_location_outlined,
          title: 'This car park is no longer listed',
        ),
      );
    }
    final prefs = context.prefs;
    final now = DateTime.now();
    final isOpen = lot.isOpenAt(now);
    final isSaved = prefs.savedLots.contains(lot.id);
    final mine = context
        .watch<CollectionCubit<ParkingSession>>()
        .items
        .where((s) => s.isActive && s.lotId == lot.id)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(lot.name),
        actions: [
          IconButton(
            tooltip: isSaved ? 'Remove from saved' : 'Save car park',
            onPressed: () => context.read<PrefsCubit>().toggleSaved(lot.id),
            icon: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          _Summary(lot: lot, isOpen: isOpen),
          const SizedBox(height: 16),
          LevelPlan(
            key: ValueKey('${mine?.id}'),
            lot: lot,
            selected: _bay,
            mine: mine?.bay,
            onSelected: (bay) =>
                setState(() => _bay = bay == _bay ? null : bay),
          ),
          const SectionHeader('Good to know'),
          _Facts(lot: lot),
          const SectionHeader('Usually busy'),
          BusyChart(percentages: lot.busyByHour, hour: now.hour),
          const SizedBox(height: 20),
          _PassCard(lot: lot),
          ReviewsSection(lot: lot),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () =>
                    context.push<void>(BookingFormPage(lot: lot, bay: _bay)),
                child: const Text('Book ahead'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: isOpen ? () => _park(lot) : null,
                child: Text(
                  !isOpen
                      ? 'Closed now'
                      : _bay == null
                      ? 'Park now'
                      : 'Park in ${ParkingLot.bayLabel(_bay!)}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.lot, required this.isOpen});

  final ParkingLot lot;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final metres = lot.distanceFrom(
      CityPlanPainter.user.dx,
      CityPlanPainter.user.dy,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lot.address, style: context.text.titleMedium),
              Text(
                '${context.prefs.distance(metres)} away, '
                '${(metres / 80).ceil()} min walk',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Pill(
                isOpen ? '${lot.freeCount} bays free' : 'Closed now',
                color: isOpen
                    ? readable(context, freeColor)
                    : context.colors.error,
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(money(lot.hourlyCents), style: context.text.headlineMedium),
            Text(
              'per hour',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.lot});

  final ParkingLot lot;

  static String _clock(int minutes) =>
      Fmt.time(DateTime(2026, 1, 1, minutes ~/ 60, minutes % 60));

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
    child: Column(
      children: [
        FactRow('Most you pay in a day', money(lot.dailyCapCents)),
        FactRow(
          'Open',
          lot.isAlwaysOpen
              ? 'Day and night'
              : '${_clock(lot.opensAt)} to ${_clock(lot.closesAt)}',
        ),
        FactRow(
          'Height limit',
          context.prefs.useMiles
              ? _feet(lot.maxHeightCm)
              : '${(lot.maxHeightCm / 100).toStringAsFixed(2)} m',
        ),
        if (lot.amenities.isNotEmpty)
          FactRow('On site', lot.amenities.map((a) => a.label).join(', ')),
      ],
    ),
  );

  static String _feet(int centimetres) {
    // Rounds down: a height limit must never read higher than it is.
    final inches = (centimetres / 2.54).floor();
    return '${inches ~/ 12} ft ${inches % 12} in';
  }
}

class _PassCard extends StatelessWidget {
  const _PassCard({required this.lot});

  final ParkingLot lot;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final pass = context
        .watch<CollectionCubit<ParkingPass>>()
        .items
        .where((p) => p.lotId == lot.id && p.isActiveAt(now))
        .firstOrNull;
    final visits = (lot.monthlyPassCents / lot.dailyCapCents).ceil();
    return AppCard(
      color: context.colors.primary.withValues(alpha: 0.08),
      onTap: () => context.push<void>(PassPage(lot: lot)),
      child: Row(
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            color: context.colors.primary,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pass == null
                      ? 'Monthly pass, ${money(lot.monthlyPassCents)}'
                      : 'Pass until ${Fmt.dayMonth(pass.until)}',
                  style: context.text.titleMedium,
                ),
                Text(
                  pass == null
                      ? 'Pays for itself after $visits full days.'
                      : 'Covers ${pass.plate}. Tap to renew.',
                  style: context.text.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
