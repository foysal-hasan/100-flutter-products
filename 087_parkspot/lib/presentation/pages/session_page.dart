import 'package:parkspot/core/core.dart';

import '../../domain/lot.dart';
import '../../domain/pricing.dart';
import '../../domain/session.dart';
import '../cubits/parking_desk.dart';
import '../widgets/common.dart';
import '../widgets/level_plan.dart';
import '../widgets/ticking.dart';
import 'receipt_page.dart';

/// A live session: time, price, bay and what to do next.
class SessionPage extends StatelessWidget {
  const SessionPage({super.key, required this.sessionId});

  final String sessionId;

  Future<void> _end(BuildContext context, ParkingSession session) async {
    final desk = ParkingDesk.of(context);
    final due = session.dueAt(DateTime.now());
    if (!desk.canPay(due)) {
      context.toast('Add a valid card or top up your wallet first');
      return;
    }
    final navigator = Navigator.of(context);
    final confirmed = await context.confirm(
      title: 'End parking?',
      message: due == 0
          ? 'Nothing more to pay.'
          : 'You will be charged ${money(due)}.',
      action: due == 0 ? 'End' : 'End and pay',
    );
    if (!confirmed) return;
    final finished = await desk.finish(session);
    if (finished == null) return;
    await navigator.pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => ReceiptPage(sessionId: finished.id)),
    );
  }

  void _extend(BuildContext context, ParkingSession session, int minutes) {
    final now = DateTime.now();
    final from = session.plannedEnd ?? now;
    final base = from.isBefore(now) ? now : from;
    context.read<CollectionCubit<ParkingSession>>().update(
      session.copyWith(plannedEnd: base.add(Duration(minutes: minutes))),
    );
  }

  Future<void> _editNote(BuildContext context, ParkingSession session) async {
    final cubit = context.read<CollectionCubit<ParkingSession>>();
    final note = await context.sheet<String>(
      (_) => _NoteSheet(initial: session.note),
    );
    if (note != null) cubit.update(session.copyWith(note: note));
  }

  @override
  Widget build(BuildContext context) {
    final session = context.select(
      (CollectionCubit<ParkingSession> c) =>
          c.state.items.where((s) => s.id == sessionId).firstOrNull,
    );
    final lot = context.select(
      (CollectionCubit<ParkingLot> c) =>
          c.state.items.where((l) => l.id == session?.lotId).firstOrNull,
    );
    if (session == null || !session.isActive) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.done_all_rounded,
          title: 'This session has ended',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(session.lotName)),
      body: Ticking(
        builder: (context, now) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            _Dial(session: session, now: now),
            const SizedBox(height: 18),
            Row(
              spacing: 10,
              children: [
                for (final minutes in const [15, 30, 60])
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () => _extend(context, session, minutes),
                      child: Text('+$minutes min'),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              child: Column(
                children: [
                  FactRow('Vehicle', session.plate),
                  FactRow('Since', Fmt.time(session.start)),
                  FactRow(
                    'Rate',
                    session.hasPass
                        ? 'Covered by your pass'
                        : '${money(session.hourlyCents)} an hour, at most '
                              '${money(session.dailyCapCents)} a day',
                  ),
                  if (session.prepaidCents > 0)
                    FactRow('Already paid', money(session.prepaidCents)),
                  FactRow(
                    'To pay if you leave now',
                    money(session.dueAt(now)),
                    isStrong: true,
                  ),
                ],
              ),
            ),
            SectionHeader(
              'Find my car',
              actionLabel: session.note.isEmpty ? 'Add note' : 'Edit note',
              onAction: () => _editNote(context, session),
            ),
            Text(
              'Bay ${ParkingLot.bayLabel(session.bay)}'
              '${session.note.isEmpty ? '' : '. ${session.note}'}',
              style: context.text.bodyLarge,
            ),
            const SizedBox(height: 12),
            if (lot != null) LevelPlan(lot: lot, mine: session.bay),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: FilledButton(
          onPressed: () => _end(context, session),
          child: const Text('End session'),
        ),
      ),
    );
  }
}

class _Dial extends StatelessWidget {
  const _Dial({required this.session, required this.now});

  final ParkingSession session;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final planned = session.plannedEnd;
    final isOverdue = session.isOverdueAt(now);
    final elapsed = session.durationAt(now);
    final tone = isOverdue ? context.colors.error : context.colors.primary;
    return Center(
      child: ProgressRing(
        value: planned == null
            ? 0
            : elapsed.inSeconds / planned.difference(session.start).inSeconds,
        size: 220,
        thickness: 14,
        color: tone,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Fmt.clock(elapsed),
              style: context.text.displaySmall?.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (planned != null)
              Text(
                isOverdue
                    ? '${spanLabel(now.difference(planned))} over'
                    : '${spanLabel(planned.difference(now))} left',
                style: context.text.titleMedium?.copyWith(color: tone),
              ),
          ],
        ),
      ),
    );
  }
}

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.initial});

  final String initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _note = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      Text('Where did you park?', style: context.text.titleLarge),
      TextField(
        controller: _note,
        autofocus: true,
        maxLength: 80,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'By the lift, next to the red pillar',
        ),
      ),
      FilledButton(
        onPressed: () => context.pop(_note.text.trim()),
        child: const Text('Save note'),
      ),
    ],
  );
}
