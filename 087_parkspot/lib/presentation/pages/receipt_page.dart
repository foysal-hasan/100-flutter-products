import 'package:flutter/services.dart';
import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import '../../domain/session.dart';
import '../widgets/common.dart';
import 'lot_page.dart';

class ReceiptPage extends StatelessWidget {
  const ReceiptPage({super.key, required this.sessionId});

  final String sessionId;

  static List<(String, String)> _rows(ParkingSession session) {
    final end = session.end!;
    return [
      ('Vehicle', session.plate),
      ('Bay', ParkingLot.bayLabel(session.bay)),
      ('Arrived', '${Fmt.weekday(session.start)}, ${Fmt.time(session.start)}'),
      ('Left', '${Fmt.weekday(end)}, ${Fmt.time(end)}'),
      ('Parked for', spanLabel(session.durationAt(end))),
      ('Rate', '${money(session.hourlyCents)} an hour'),
      if (session.hasPass) ('Saved by your pass', money(session.withoutPass)),
      if (session.prepaidCents > 0)
        ('Paid when booking', money(session.prepaidCents)),
      if (session.walletCents > 0) ('From wallet', money(session.walletCents)),
      if (session.cardCents > 0) (session.cardLabel, money(session.cardCents)),
    ];
  }

  Future<void> _copy(BuildContext context, ParkingSession session) async {
    await Clipboard.setData(
      ClipboardData(
        text: [
          'ParkSpot receipt ${session.id}',
          session.lotName,
          for (final (label, value) in _rows(session)) '$label: $value',
          'Total: ${money(session.priceAt(session.end!))}',
        ].join('\n'),
      ),
    );
    if (context.mounted) context.toast('Receipt copied');
  }

  @override
  Widget build(BuildContext context) {
    final session = context.select(
      (CollectionCubit<ParkingSession> c) =>
          c.state.items.where((s) => s.id == sessionId).firstOrNull,
    );
    if (session == null || session.isActive) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Receipt not found',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt'),
        actions: [
          IconButton(
            tooltip: 'Copy receipt',
            onPressed: () => _copy(context, session),
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Column(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 48,
                  color: readable(context, freeColor),
                ),
                const SizedBox(height: 10),
                Text(
                  money(session.priceAt(session.end!)),
                  style: context.text.displaySmall,
                ),
                Text(session.lotName, style: context.text.titleMedium),
                const SizedBox(height: 20),
                CustomPaint(
                  size: const Size(double.infinity, 1),
                  painter: _TearLine(context.colors.outline),
                ),
                const SizedBox(height: 10),
                for (final (label, value) in _rows(session))
                  FactRow(label, value),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => context.push<void>(LotPage(lotId: session.lotId)),
            child: Text('Open ${session.lotName}'),
          ),
        ],
      ),
    );
  }
}

class _TearLine extends CustomPainter {
  const _TearLine(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, 0), Offset(x + 5, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_TearLine old) => old.color != color;
}
