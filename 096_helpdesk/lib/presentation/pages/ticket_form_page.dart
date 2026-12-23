import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/sla.dart';
import '../../domain/ticket.dart';
import '../../domain/ticket_actions.dart';
import '../desk.dart';
import 'customer_form_page.dart';

/// Creates a ticket, or edits the details of [ticket].
class TicketFormPage extends StatefulWidget {
  const TicketFormPage({super.key, this.ticket, this.customerId});

  final Ticket? ticket;

  /// Preselects the customer of a new ticket.
  final String? customerId;

  @override
  State<TicketFormPage> createState() => _TicketFormPageState();
}

class _TicketFormPageState extends State<TicketFormPage> {
  final _form = GlobalKey<FormState>();
  late final _subject = TextEditingController(text: widget.ticket?.subject);
  late final _tags = TextEditingController(
    text: widget.ticket?.tags.join(', '),
  );
  final _body = TextEditingController();
  late String? _customerId = widget.ticket?.customerId ?? widget.customerId;
  late Priority _priority = widget.ticket?.priority ?? Priority.normal;
  late Topic _topic = widget.ticket?.topic ?? Topic.technical;
  late Channel _channel = widget.ticket?.channel ?? Channel.phone;
  bool _autoAssign = true;

  bool get _isNew => widget.ticket == null;

  @override
  void dispose() {
    _subject.dispose();
    _tags.dispose();
    _body.dispose();
    super.dispose();
  }

  List<String> get _tagList => _tags.text
      .toLowerCase()
      .split(',')
      .map((t) => t.trim().replaceAll('#', ''))
      .where((t) => t.isNotEmpty)
      .toSet()
      .toList();

  Future<void> _newCustomer() async {
    final id = await context.push<String>(const CustomerFormPage());
    if (id != null && mounted) setState(() => _customerId = id);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final desk = Desk.read(context);
    final now = DateTime.now();
    if (!_isNew) {
      final before = widget.ticket!;
      final after = before.copyWith(
        subject: _subject.text.trim(),
        customerId: _customerId,
        topic: _topic,
        channel: _channel,
        tags: _tagList,
      );
      context.pop<void>();
      if (after == before && _priority == before.priority) return;
      context.saveTickets(
        [
          after
              .changePriority(_priority, meId, now)
              .logged(meId, 'edited the details', now),
        ],
        'Changes saved',
        previous: [before],
      );
      return;
    }
    var ticket = Ticket(
      id: nextTicketNumber(desk.tickets),
      subject: _subject.text.trim(),
      customerId: _customerId!,
      priority: _priority,
      topic: _topic,
      channel: _channel,
      tags: _tagList,
      createdAt: now,
      messages: [
        Message(
          authorId: _customerId!,
          body: _body.text.trim(),
          sentAt: now,
          kind: MessageKind.customer,
        ),
      ],
    ).logged(meId, 'created the ticket', now);
    final owner = _autoAssign
        ? suggestAgent(desk.tickets, desk.agents, _topic)
        : null;
    if (owner != null) {
      ticket = ticket.assignTo(owner.id, owner.name, meId, now);
    }
    context.read<CollectionCubit<Ticket>>().add(ticket);
    context
      ..pop<void>()
      ..toast(
        owner == null
            ? '#${ticket.id} created without an owner'
            : '#${ticket.id} created for ${owner.name}',
      );
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final policy = SlaPolicy.of(_priority, desk.policies);
    final suggested = suggestAgent(desk.tickets, desk.agents, _topic);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isNew ? 'New ticket' : 'Edit #${widget.ticket!.id}'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _save,
            child: Text(_isNew ? 'Create ticket' : 'Save changes'),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    key: ValueKey('customer_$_customerId'),
                    initialValue: desk.customer(_customerId ?? '')?.id,
                    isExpanded: true,
                    validator: Validators.required,
                    decoration: const InputDecoration(labelText: 'Customer'),
                    items: [
                      for (final c in desk.customers)
                        DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            '${c.name}, ${c.company}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (v) => setState(() => _customerId = v),
                  ),
                ),
                IconButton(
                  tooltip: 'New customer',
                  onPressed: _newCustomer,
                  icon: const Icon(Icons.person_add_alt_rounded),
                ),
              ],
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _subject,
              validator: Validators.required,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            if (_isNew) ...[
              const SizedBox(height: Gap.lg),
              TextFormField(
                controller: _body,
                validator: Validators.required,
                minLines: 4,
                maxLines: 8,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'What the customer reported',
                  alignLabelWithHint: true,
                ),
              ),
            ],
            const SectionHeader('Priority'),
            ChoiceChips<Priority>(
              values: Priority.values,
              selected: _priority,
              labelOf: (p) => p.label,
              onSelected: (p) => setState(() => _priority = p),
            ),
            const SizedBox(height: Gap.sm),
            Text(
              'Reply within ${policy.responseHours}h, resolve within '
              '${policy.resolutionHours}h'
              '${policy.officeHoursOnly ? ', counted in office hours' : ''}.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SectionHeader('Topic'),
            ChoiceChips<Topic>(
              values: Topic.values,
              selected: _topic,
              labelOf: (t) => t.label,
              onSelected: (t) => setState(() => _topic = t),
            ),
            const SectionHeader('Received by'),
            ChoiceChips<Channel>(
              values: Channel.values,
              selected: _channel,
              labelOf: (c) => c.label,
              onSelected: (c) => setState(() => _channel = c),
            ),
            const SizedBox(height: Gap.xl),
            TextFormField(
              controller: _tags,
              decoration: const InputDecoration(
                labelText: 'Tags',
                hintText: 'invoice, refund',
              ),
            ),
            if (_isNew) ...[
              const SizedBox(height: Gap.lg),
              Card(
                child: SwitchListTile(
                  title: const Text('Assign automatically'),
                  subtitle: Text(
                    suggested == null
                        ? 'Everyone is away or at capacity'
                        : 'Goes to ${suggested.name}, who has the most room',
                  ),
                  value: _autoAssign && suggested != null,
                  onChanged: suggested == null
                      ? null
                      : (v) => setState(() => _autoAssign = v),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
