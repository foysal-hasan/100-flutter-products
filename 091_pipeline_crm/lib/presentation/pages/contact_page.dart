import 'package:flutter/services.dart';
import 'package:pipeline_crm/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/contact.dart';
import '../../domain/deal.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/sales_desk.dart';
import '../widgets/activity_tile.dart';
import '../widgets/deal_card.dart';
import '../widgets/lookups.dart';
import '../widgets/people_tiles.dart';
import 'contact_form_page.dart';
import 'deal_form_page.dart';
import '../widgets/tone_pill.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key, required this.contactId});

  final String contactId;

  Future<void> _delete(BuildContext context, Contact contact) async {
    final contacts = context.read<CollectionCubit<Contact>>();
    final confirmed = await context.confirm(
      title: 'Delete ${contact.name}?',
      action: 'Delete',
    );
    if (!confirmed || !context.mounted) return;
    contacts.remove(contact.id);
    context
      ..undoToast('${contact.name} deleted', () => contacts.add(contact))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final contact = context.contact(contactId);
    if (contact == null) return Scaffold(appBar: AppBar());
    final company = context.company(contact.companyId);
    final deals = context
        .watch<CollectionCubit<Deal>>()
        .items
        .where((d) => d.contactId == contactId)
        .toList();
    final dealIds = {for (final d in deals) d.id};
    final history =
        context
            .watch<CollectionCubit<Activity>>()
            .items
            .where((a) => dealIds.contains(a.dealId))
            .toList()
          ..sort((a, b) => b.due.compareTo(a.due));
    final access = context.access;
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (access.canCreate)
            IconButton(
              tooltip: 'Edit contact',
              onPressed: () =>
                  context.push<String>(ContactFormPage(contact: contact)),
              icon: const Icon(Icons.edit_outlined),
            ),
          if (access.canCreate)
            IconButton(
              tooltip: deals.isEmpty
                  ? 'Delete contact'
                  : 'Contacts with deals cannot be deleted',
              onPressed: deals.isEmpty ? () => _delete(context, contact) : null,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Row(
            spacing: 16,
            children: [
              Avatar(contact.name, size: 64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact.name, style: context.text.headlineSmall),
                    Text(
                      contact.role,
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    if (contact.isDecisionMaker) ...[
                      const SizedBox(height: 6),
                      const TonePill(
                        'Decision maker',
                        icon: Icons.verified_outlined,
                        color: Color(0xFFB45309),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          RowGroup(
            children: [
              _CopyRow(Icons.mail_outline_rounded, contact.email, 'Email'),
              _CopyRow(Icons.call_outlined, contact.phone, 'Phone number'),
            ],
          ),
          if (company != null) ...[
            const SectionHeader('Company'),
            RowGroup(children: [CompanyTile(company)]),
          ],
          SectionHeader(
            'Deals (${deals.length})',
            actionLabel: access.canCreate ? 'New deal' : null,
            onAction: () =>
                context.push<void>(DealFormPage(contactId: contactId)),
          ),
          if (deals.isEmpty)
            const AppCard(child: Text('No deals with this contact yet.'))
          else
            RowGroup(children: [for (final d in deals) DealRow(d)]),
          if (history.isNotEmpty) ...[
            const SectionHeader('Activities'),
            RowGroup(
              children: [for (final a in history.take(6)) ActivityTile(a)],
            ),
          ],
        ],
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow(this.icon, this.value, this.label);

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.fromLTRB(14, 0, 6, 0),
    leading: Icon(icon, color: context.colors.primary),
    title: Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.text.titleSmall,
    ),
    trailing: IconButton(
      tooltip: 'Copy ${label.toLowerCase()}',
      onPressed: () {
        Clipboard.setData(ClipboardData(text: value));
        context.toast('$label copied');
      },
      icon: const Icon(Icons.copy_rounded, size: 18),
    ),
  );
}
