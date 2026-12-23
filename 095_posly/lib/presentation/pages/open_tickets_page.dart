import 'package:posly/core/core.dart';

import '../../domain/ticket.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/shop_desk.dart';
import '../cubits/ticket_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/tone_pill.dart';

class OpenTicketsPage extends StatelessWidget {
  const OpenTicketsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Open tickets')),
    body: CollectionView<OpenTicket>(
      empty: const EmptyState(
        icon: Icons.table_restaurant_outlined,
        title: 'No open tickets',
        message: 'Park a ticket to serve the next guest first.',
      ),
      builder: (context, items) {
        final sorted = [...items]
          ..sort((a, b) => a.openedAt.compareTo(b.openedAt));
        final total = sorted.fold<int>(0, (s, t) => s + t.ticket.totalCents);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          children: [
            Muted(
              '${plural(sorted.length, 'ticket')}, ${context.money(total)} to collect',
            ),
            const SizedBox(height: 12),
            for (final t in sorted)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _OpenTicketCard(t),
              ),
          ],
        );
      },
    ),
  );
}

class _OpenTicketCard extends StatelessWidget {
  const _OpenTicketCard(this.open);

  final OpenTicket open;

  void _resume(BuildContext context) {
    final cubit = context.read<TicketCubit>();
    if (!cubit.state.isEmpty && cubit.source?.id != open.id) {
      context.toast('Finish or park the current ticket first');
      return;
    }
    cubit.resume(open);
    context.pop<void>();
  }

  Future<void> _discard(BuildContext context) async {
    final desk = ShopDesk.of(context);
    final cubit = context.read<TicketCubit>();
    final confirmed = await context.confirm(
      title: 'Discard ${open.ticket.name}?',
      message: 'This is written to the audit trail.',
      action: 'Discard',
    );
    if (!confirmed) return;
    if (cubit.source?.id == open.id) cubit.clear();
    await desk.discardOpenTicket(open);
  }

  @override
  Widget build(BuildContext context) {
    final minutes = DateTime.now().difference(open.openedAt).inMinutes;
    final isOld = minutes >= 180;
    return AppCard(
      onTap: () => _resume(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: Text(open.ticket.name, style: context.text.titleLarge),
              ),
              TonePill(
                minutes < 60
                    ? '$minutes min'
                    : '${minutes ~/ 60} h ${minutes % 60} min',
                icon: Icons.schedule_rounded,
                color: isOld ? context.colors.error : null,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Muted(
            open.ticket.lines
                .map((l) => '${l.quantity} × ${l.name}')
                .join(', '),
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.money(open.ticket.totalCents),
                  style: context.text.titleLarge,
                ),
              ),
              TextButton(
                onPressed: () => _discard(context),
                child: const Text('Discard'),
              ),
              FilledButton.tonal(
                style: FilledButton.styleFrom(minimumSize: const Size(64, 42)),
                onPressed: () => _resume(context),
                child: const Text('Continue'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
