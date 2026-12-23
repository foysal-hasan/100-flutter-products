import 'package:flutter/services.dart';
import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../desk.dart';
import '../widgets/ticket_row.dart';
import 'customer_form_page.dart';
import 'ticket_form_page.dart';
import '../widgets/tone.dart';

class CustomerPage extends StatelessWidget {
  const CustomerPage({super.key, required this.id});

  final String id;

  Future<void> _delete(BuildContext context, Customer c, int open) async {
    if (open > 0) {
      context.toast('Solve the $open open tickets first');
      return;
    }
    if (await context.confirm(
          title: 'Delete ${c.name}?',
          message: 'Past tickets stay, without contact details.',
          action: 'Delete',
        ) &&
        context.mounted) {
      context
        ..removeWithUndo<Customer>(c, '${c.name} deleted')
        ..pop<void>();
    }
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final customer = desk.customer(id);
    if (customer == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Customer not found',
        ),
      );
    }
    final tickets = desk.tickets.where((t) => t.customerId == id).toList();
    final open = tickets.where((t) => !t.isSolved).toList();
    final solved = tickets.where((t) => t.isSolved).toList();
    final ratings = [for (final t in solved) ?t.rating];
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit customer',
            onPressed: () =>
                context.push<String>(CustomerFormPage(customer: customer)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete customer',
            onPressed: () => _delete(context, customer, open.length),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'customer_ticket',
        onPressed: () => context.push<void>(TicketFormPage(customerId: id)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ticket'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          Row(
            spacing: Gap.lg,
            children: [
              Avatar(customer.name, size: 64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(customer.name, style: context.text.headlineSmall),
                    Text(customer.company, style: context.text.bodyMedium),
                    Pill(
                      customer.plan.label,
                      color: context.tone(customer.plan.color),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(label: 'Open', value: '${open.length}'),
              ),
              Expanded(
                child: StatTile(label: 'Solved', value: '${solved.length}'),
              ),
              Expanded(
                child: StatTile(
                  label: 'Avg rating',
                  value: ratings.isEmpty
                      ? '-'
                      : (ratings.reduce((a, b) => a + b) / ratings.length)
                            .toStringAsFixed(1),
                ),
              ),
            ],
          ),
          if (customer.note.isNotEmpty) ...[
            const SizedBox(height: Gap.md),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  const Icon(Icons.sticky_note_2_outlined, size: 20),
                  Expanded(child: Text(customer.note)),
                ],
              ),
            ),
          ],
          const SectionHeader('Contact'),
          Card(
            child: Column(
              children: [
                _ContactRow(Icons.mail_outline_rounded, customer.email),
                if (customer.phone.isNotEmpty) ...[
                  const Divider(indent: 56),
                  _ContactRow(Icons.call_outlined, customer.phone),
                ],
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.event_available_outlined),
                  title: Text('Customer since ${Fmt.date(customer.since)}'),
                ),
              ],
            ),
          ),
          const SectionHeader('Open tickets'),
          TicketGroup(open, emptyText: 'Nothing open for ${customer.name}'),
          if (solved.isNotEmpty) ...[
            const SectionHeader('Solved'),
            TicketGroup(solved),
          ],
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow(this.icon, this.value);

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
    trailing: IconButton(
      tooltip: 'Copy',
      icon: const Icon(Icons.copy_rounded, size: 18),
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: value));
        if (context.mounted) context.toast('Copied');
      },
    ),
  );
}
