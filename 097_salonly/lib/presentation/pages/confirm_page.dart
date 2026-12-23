import 'package:salonly/core/core.dart';

import '../../domain/catalogue.dart';
import '../../domain/insights.dart';
import '../../domain/rewards.dart';
import '../../domain/visit.dart';
import '../salon.dart';
import '../widgets/visit_card.dart';
import 'booked_page.dart';

/// Second booking step: credits, note and the final price.
class ConfirmPage extends StatefulWidget {
  const ConfirmPage({
    super.key,
    required this.service,
    required this.lines,
    required this.artist,
    required this.start,
    required this.clientId,
  });

  final SalonService service;
  final List<VisitLine> lines;
  final Artist artist;
  final DateTime start;
  final String clientId;

  @override
  State<ConfirmPage> createState() => _ConfirmPageState();
}

class _ConfirmPageState extends State<ConfirmPage> {
  final _note = TextEditingController();
  Reward? _reward;
  GiftCard? _gift;
  bool _busy = false;

  bool get _isMine => widget.clientId == meId;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Quote _quote(Salon salon) => Quote(
    lines: widget.lines,
    reward: _reward,
    giftCard: _gift,
    giftBalance: _gift?.balance(salon.visits) ?? 0,
  );

  Future<void> _book() async {
    final salon = Salon.read(context);
    final free = salon
        .slots(
          from: [widget.artist],
          day: widget.start,
          minutes: _quote(salon).minutes,
        )
        .containsKey(widget.start);
    if (!free) {
      context
        ..toast('That time was just taken. Please choose another.')
        ..pop<void>();
      return;
    }
    setState(() => _busy = true);
    final quote = _quote(salon);
    final visit =
        Visit(
          id: newId(),
          clientId: widget.clientId,
          serviceId: widget.service.id,
          artistId: widget.artist.id,
          start: widget.start,
          lines: widget.lines,
          pointsSpent: _reward?.points ?? 0,
          rewardCents: quote.rewardCents,
          giftCode: quote.giftCode,
          giftCents: quote.giftCents,
          note: _note.text.trim(),
        ).logged(
          DateTime.now(),
          _isMine ? 'Booked in the app' : 'Booked by the front desk',
          byStaff: !_isMine,
        );
    final waitlist = context.read<CollectionCubit<WaitlistEntry>>();
    final saved = await context.read<CollectionCubit<Visit>>().add(visit);
    if (!mounted) return;
    if (!saved) {
      setState(() => _busy = false);
      return;
    }
    for (final w in salon.waitlist) {
      if (_isMine &&
          w.serviceId == visit.serviceId &&
          w.day.isSameDay(visit.start)) {
        await waitlist.remove(w.id);
      }
    }
    if (!mounted) return;
    await Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => BookedPage(visitId: visit.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final quote = _quote(salon);
    final rewards = Reward.values
        .where((r) => r.points <= salon.points)
        .toList();
    final end = widget.start.add(Duration(minutes: quote.minutes));
    return Scaffold(
      appBar: AppBar(title: const Text('Review and book')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
          child: FilledButton(
            onPressed: _busy ? null : _book,
            child: Text('Confirm · ${money(quote.total)} at the salon'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          AppCard(
            child: Row(
              spacing: 14,
              children: [
                Avatar(widget.artist.name, size: 56),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        Fmt.weekday(widget.start),
                        style: context.text.titleLarge,
                      ),
                      Text(
                        '${Fmt.time(widget.start)} to ${Fmt.time(end)} with '
                        '${widget.artist.name}',
                      ),
                      if (!_isMine)
                        Text('For ${salon.clientName(widget.clientId)}'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_isMine && rewards.isNotEmpty) ...[
            SectionHeader('Use your ${salon.points} points'),
            ChoiceChips<Reward?>(
              values: [null, ...rewards],
              selected: _reward,
              labelOf: (r) =>
                  r == null ? 'Keep them' : '${money(r.cents)} for ${r.points}',
              onSelected: (r) => setState(() => _reward = r),
            ),
          ],
          if (_isMine && salon.wallet.isNotEmpty) ...[
            const SectionHeader('Gift card'),
            ChoiceChips<GiftCard?>(
              values: [null, ...salon.wallet],
              selected: _gift,
              labelOf: (g) => g == null
                  ? 'None'
                  : '${g.id} · ${money(g.balance(salon.visits))}',
              onSelected: (g) => setState(() => _gift = g),
            ),
          ],
          const SizedBox(height: Gap.xl),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 4,
            maxLength: 200,
            decoration: const InputDecoration(
              labelText: 'Note for your artist (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: Gap.sm),
          AppCard(
            child: Column(
              children: [
                for (final l in widget.lines) AmountRow(l.name, money(l.cents)),
                if (quote.rewardCents > 0)
                  AmountRow('Points reward', '-${money(quote.rewardCents)}'),
                if (quote.giftCents > 0)
                  AmountRow('Gift card', '-${money(quote.giftCents)}'),
                const Divider(height: 20),
                AmountRow('Pay at the salon', money(quote.total), strong: true),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(
            widget.start.difference(DateTime.now()) < VisitPolicy.freeUntil
                ? 'This visit is less than a day away. Cancelling it costs '
                      'half the price.'
                : 'Free to cancel until '
                      '${Fmt.weekday(widget.start.subtract(VisitPolicy.freeUntil))} '
                      'at ${Fmt.time(widget.start)}. After that, half the '
                      'price is due.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
