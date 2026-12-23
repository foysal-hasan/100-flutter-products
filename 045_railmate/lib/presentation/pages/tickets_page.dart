import 'package:railmate/core/core.dart';

import '../../domain/journey.dart';
import '../../domain/network.dart';
import '../../domain/ticket.dart';
import '../rail_context.dart';
import '../widgets/pass_card.dart';
import '../widgets/rail_bits.dart';
import 'insights_page.dart';
import 'pass_form_page.dart';
import 'ticket_page.dart';
import '../widgets/ticket_card.dart';

enum _Tab { active, past, passes }

class TicketsPage extends StatefulWidget {
  const TicketsPage({super.key});

  @override
  State<TicketsPage> createState() => _TicketsPageState();
}

class _TicketsPageState extends State<TicketsPage> {
  final _search = TextEditingController();
  _Tab _tab = _Tab.active;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Wallet'),
      actions: [
        IconButton(
          tooltip: 'Travel insights',
          onPressed: () => context.push<void>(const InsightsPage()),
          icon: const Icon(Icons.insights_rounded),
        ),
        const SizedBox(width: 6),
      ],
    ),
    floatingActionButton: _tab != _Tab.passes
        ? null
        : FloatingActionButton.extended(
            heroTag: 'buyPass',
            onPressed: () => context.push<void>(const PassFormPage()),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Buy a pass'),
          ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<_Tab>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: _Tab.active, label: Text('Tickets')),
                ButtonSegment(value: _Tab.past, label: Text('History')),
                ButtonSegment(value: _Tab.passes, label: Text('Passes')),
              ],
              selected: {_tab},
              onSelectionChanged: (v) => setState(() => _tab = v.first),
            ),
          ),
        ),
        Expanded(
          child: switch (_tab) {
            _Tab.active => const _ActiveTickets(),
            _Tab.past => _History(
              search: _search,
              onChanged: () => setState(() {}),
            ),
            _Tab.passes => const _Passes(),
          },
        ),
      ],
    ),
  );
}

/// Tickets with their journeys, split into what is ahead and what is done.
List<(RailTicket, Journey)> _entries(
  BuildContext context, {
  required bool isPast,
}) {
  final now = DateTime.now();
  final result = [
    for (final t in context.watch<TicketCubit>().items)
      if (context.journeyOf(t) case final j?)
        if ((t.phase(j, now) == TicketPhase.used ||
                t.phase(j, now) == TicketPhase.refunded) ==
            isPast)
          (t, j),
  ];
  return result..sort(
    (a, b) => isPast
        ? b.$1.date.compareTo(a.$1.date)
        : a.$1.departureOf(a.$2).compareTo(b.$1.departureOf(b.$2)),
  );
}

class _ActiveTickets extends StatelessWidget {
  const _ActiveTickets();

  @override
  Widget build(BuildContext context) {
    final tickets = _entries(context, isPast: false);
    if (tickets.isEmpty) {
      return EmptyState(
        icon: Icons.confirmation_number_outlined,
        title: 'No tickets ahead',
        message: 'Plan a journey and your ticket waits here, offline too.',
        actionLabel: 'Plan a journey',
        onAction: () => AppShell.goTo(context, 0),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      children: [
        for (final (ticket, journey) in tickets)
          TicketCard(ticket: ticket, journey: journey),
      ],
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.search, required this.onChanged});

  final TextEditingController search;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final trains = context.watch<TrainCubit>().items;
    final needle = search.text.trim().toLowerCase();
    final shown = _entries(context, isPast: true).where((e) {
      final text =
          '${context.stationName(e.$1.from)} ${context.stationName(e.$1.to)} '
          '${e.$1.id}';
      return text.toLowerCase().contains(needle);
    }).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
      children: [
        SearchField(
          controller: search,
          hint: 'Station or ticket number',
          onChanged: (_) => onChanged(),
        ),
        const SizedBox(height: 8),
        if (shown.isEmpty)
          EmptyState(
            icon: Icons.history_rounded,
            title: needle.isEmpty ? 'No trips yet' : 'No trips match',
            actionLabel: needle.isEmpty ? null : 'Clear search',
            onAction: () {
              search.clear();
              onChanged();
            },
          ),
        for (final (ticket, journey) in shown)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              '${context.stationName(ticket.from)} to '
              '${context.stationName(ticket.to)}',
              style: context.text.titleSmall,
            ),
            subtitle: Text(
              '${Fmt.date(ticket.date)}, ${clockOf(journey.departs)}',
            ),
            trailing: ticket.isRefunded
                ? Pill('Refunded', color: context.colors.onSurfaceVariant)
                : ticket.claimCents != null
                ? const Pill('Claimed', color: onTimeColor)
                : ticket.claimable(journey, trains, now) > 0
                ? const Pill('Claim', color: lateColor)
                : Text(
                    ticket.passId == null ? price(ticket.cents) : 'Pass',
                    style: context.text.titleSmall,
                  ),
            onTap: () => context.push<void>(TicketPage(ticketId: ticket.id)),
          ),
      ],
    );
  }
}

class _Passes extends StatelessWidget {
  const _Passes();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final passes = [...context.watch<PassCubit>().items]
      ..sort((a, b) => b.end.compareTo(a.end));
    final active = passes.where((p) => !p.isExpired(now)).toList();
    final expired = passes.where((p) => p.isExpired(now)).toList();
    if (passes.isEmpty) {
      return const EmptyState(
        icon: Icons.badge_outlined,
        title: 'No season passes',
        message: 'Travelling the same route often? A pass pays off quickly.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
      children: [
        for (final pass in active) PassCard(pass),
        if (expired.isNotEmpty) const SectionHeader('Expired'),
        for (final pass in expired)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(
              '${context.stationName(pass.from)} and '
              '${context.stationName(pass.to)}',
            ),
            subtitle: Text('Ended ${Fmt.date(pass.end)}'),
            trailing: Text(price(pass.cents), style: context.text.titleSmall),
          ),
      ],
    );
  }
}
