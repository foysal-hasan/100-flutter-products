import 'dart:math';

import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../../domain/visit.dart';
import '../widgets/bits.dart';
import '../widgets/party_card.dart';
import 'ticket_page.dart';

/// Date, entry time, visitors and exhibition add-on.
class TicketFormPage extends StatefulWidget {
  const TicketFormPage({super.key, this.show});

  final Exhibition? show;

  @override
  State<TicketFormPage> createState() => _TicketFormPageState();
}

class _TicketFormPageState extends State<TicketFormPage> {
  late DateTime _day = _firstDay();
  DateTime? _slot;
  Party _party = const Party();
  late String _showId = widget.show?.id ?? '';
  bool _busy = false;

  /// The next day with an entry time ahead, not before the show opens.
  DateTime _firstDay() {
    final now = DateTime.now();
    final opens = widget.show?.opens;
    var day = opens != null && opens.isAfter(now) ? opens : now.dateOnly;
    while (!Hours.slots(day).any((s) => s.isAfter(now))) {
      day = DateTime(day.year, day.month, day.day + 1);
    }
    return day;
  }

  Future<void> _buy(int total) async {
    setState(() => _busy = true);
    const letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random();
    final ticket = Ticket(
      id: newId(),
      code:
          'MU-${[for (var i = 0; i < 4; i++) letters[random.nextInt(letters.length)]].join()}',
      at: _slot!,
      party: _party,
      paidCents: total,
      exhibitionId: _showId,
    );
    final saved = await context.read<CollectionCubit<Ticket>>().add(ticket);
    if (!mounted) return;
    if (!saved) return setState(() => _busy = false);
    await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(
        builder: (_) => TicketPage(ticketId: ticket.id, isNew: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final sales = context.watch<CollectionCubit<SlotSale>>().items;
    final tickets = context.watch<CollectionCubit<Ticket>>().items;
    final shows = context
        .watch<CollectionCubit<Exhibition>>()
        .items
        .where((s) => s.ticketed && s.isOnView(_day))
        .toList();
    final withShow = shows.any((s) => s.id == _showId);
    final slot = _slot;
    final problem = ticketProblem(
      _party,
      slot,
      slot == null ? 0 : placesLeft(slot, sales, tickets),
      now,
    );
    final total = _party.total(withShow: withShow);
    return Scaffold(
      appBar: AppBar(title: const Text('Book tickets')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: problem != null || _busy
                ? null
                : () {
                    if (!withShow) _showId = '';
                    _buy(total);
                  },
            child: Text(
              problem ??
                  (total == 0 ? 'Get free tickets' : 'Buy for ${cents(total)}'),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _DayStrip(
            first: _firstDay(),
            selected: _day,
            onSelected: (d) => setState(() {
              _day = d;
              _slot = null;
            }),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SectionHeader('Entry time'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final s in Hours.slots(_day))
                      _SlotChip(
                        slot: s,
                        left: s.isBefore(now)
                            ? 0
                            : placesLeft(s, sales, tickets),
                        selected: s == slot,
                        onTap: () => setState(() => _slot = s),
                      ),
                  ],
                ),
                const SectionHeader('Visitors'),
                PartyCard(
                  party: _party,
                  onChanged: (p) => setState(() => _party = p),
                ),
                if (shows.isNotEmpty) ...[
                  const SectionHeader('Add an exhibition'),
                  Card(
                    child: Column(
                      children: [
                        for (final (i, (id, title)) in [
                          ('', 'General admission only'),
                          for (final s in shows) (s.id, s.title),
                        ].indexed) ...[
                          if (i > 0) const Divider(indent: 14),
                          RowTile(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            leading: Icon(
                              id == (withShow ? _showId : '')
                                  ? Icons.radio_button_checked_rounded
                                  : Icons.radio_button_off_rounded,
                              color: context.colors.primary,
                            ),
                            title: title,
                            subtitle: id.isEmpty
                                ? 'All other galleries'
                                : '${cents(Party.showCents)} per visitor over 12',
                            onTap: () => setState(() => _showId = id),
                          ),
                        ],
                      ],
                    ),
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

class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.first,
    required this.selected,
    required this.onSelected,
  });

  final DateTime first;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 86,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: 21,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, i) {
        final day = DateTime(first.year, first.month, first.day + i);
        final closed = Hours.isClosed(day);
        final active = day == selected;
        final ink = active
            ? context.colors.onPrimary
            : context.colors.onSurface.withValues(alpha: closed ? 0.35 : 1);
        return Material(
          color: active
              ? context.colors.primary
              : context.colors.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: BorderSide(color: context.colors.outlineVariant),
          ),
          child: InkWell(
            onTap: closed ? null : () => onSelected(day),
            child: SizedBox(
              width: 60,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    Fmt.pattern('EEE', day),
                    style: context.text.labelMedium?.copyWith(color: ink),
                  ),
                  Text(
                    '${day.day}',
                    style: context.text.headlineSmall?.copyWith(color: ink),
                  ),
                  Text(
                    closed ? 'Closed' : Fmt.pattern('MMM', day),
                    style: context.text.labelSmall?.copyWith(color: ink),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({
    required this.slot,
    required this.left,
    required this.selected,
    required this.onTap,
  });

  final DateTime slot;
  final int left;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(
      left > 0 && left <= 8 ? '${Fmt.time(slot)}, $left left' : Fmt.time(slot),
      style: TextStyle(
        color: selected
            ? context.colors.onPrimary
            : context.colors.onSurface.withValues(alpha: left == 0 ? 0.35 : 1),
        decoration: left == 0 ? TextDecoration.lineThrough : null,
      ),
    ),
    selected: selected,
    onSelected: left == 0 ? null : (_) => onTap(),
  );
}
