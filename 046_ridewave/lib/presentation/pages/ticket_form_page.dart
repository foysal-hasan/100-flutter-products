import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';
import '../../domain/ride.dart';
import '../../domain/support.dart';
import '../widgets/bits.dart';
import 'support_page.dart';
import 'ticket_page.dart';

/// Opens a support request about one trip.
class TicketFormPage extends StatefulWidget {
  const TicketFormPage({super.key, this.rideId});

  final String? rideId;

  @override
  State<TicketFormPage> createState() => _TicketFormPageState();
}

class _TicketFormPageState extends State<TicketFormPage> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();
  late String? _rideId = widget.rideId;
  TicketTopic _topic = TicketTopic.lostItem;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate() || _rideId == null) return;
    final now = DateTime.now();
    final ticket = Ticket(
      id: newId(),
      rideId: _rideId!,
      topic: _topic,
      messages: [TicketMessage(text: _text.text.trim(), at: now)],
    );
    if (!await context.read<CollectionCubit<Ticket>>().add(ticket)) return;
    if (!mounted) return;
    await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => TicketPage(ticketId: ticket.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final tickets = context.watch<CollectionCubit<Ticket>>().items;
    final rides =
        context
            .watch<CollectionCubit<Ride>>()
            .items
            .where((r) => reportBlocker(r, tickets, now) == null)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    return Scaffold(
      appBar: AppBar(title: const Text('New request')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Text('Which trip?', style: context.text.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue: rides.any((r) => r.id == _rideId) ? _rideId : null,
              validator: (v) => v == null ? 'Choose a trip' : null,
              decoration: const InputDecoration(hintText: 'Choose a trip'),
              items: [
                for (final r in rides)
                  DropdownMenuItem(
                    value: r.id,
                    child: Text(
                      '${Fmt.dayMonth(r.date)}, ${r.destination.name}, '
                      '${cents(r.total)}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) => setState(() => _rideId = v),
            ),
            const SizedBox(height: Gap.xl),
            Text('What happened?', style: context.text.titleMedium),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  for (final (i, t) in TicketTopic.values.indexed) ...[
                    if (i > 0) const Divider(indent: 68),
                    RowTile(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      leading: IconBadge(topicIcon(t), size: 40),
                      title: t.label,
                      subtitle: switch (t) {
                        TicketTopic.lostItem => 'We ask your driver right away',
                        TicketTopic.fare => 'Reviewed within one day',
                        TicketTopic.driver => 'Shared without your name',
                        TicketTopic.safety => 'Answered first, day or night',
                      },
                      trailing: Icon(
                        t == _topic
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_off_rounded,
                      ),
                      onTap: () => setState(() => _topic = t),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Gap.xl),
            TextFormField(
              controller: _text,
              minLines: 4,
              maxLines: 8,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              validator: (v) => (v ?? '').trim().length < 10
                  ? 'Add a little more detail'
                  : null,
              decoration: const InputDecoration(
                labelText: 'Details',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: Gap.md),
            FilledButton(onPressed: _submit, child: const Text('Send request')),
          ],
        ),
      ),
    );
  }
}
