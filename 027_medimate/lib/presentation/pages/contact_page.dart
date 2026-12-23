import 'package:flutter/services.dart';
import 'package:medimate/core/core.dart';

import '../../domain/care.dart';
import '../widgets/care_style.dart';
import '../widgets/layout.dart';
import '../widgets/med_context.dart';
import '../widgets/pill_art.dart';
import 'contact_form_page.dart';
import 'health_page.dart';
import 'medication_page.dart';
import 'visit_form_page.dart';

class ContactPage extends StatelessWidget {
  const ContactPage({super.key, required this.contactId});

  final String contactId;

  Future<void> _copy(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) context.toast('$value copied');
  }

  void _delete(BuildContext context, CareContact contact, int visits) {
    if (visits > 0) {
      return context.toast('Delete the visits with ${contact.name} first');
    }
    context
      ..removeWithUndo<CareContact>(contact, '${contact.name} deleted')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final contact = context.contacts
        .where((c) => c.id == contactId)
        .firstOrNull;
    if (contact == null) return const Scaffold();
    final visits =
        context.visits.where((v) => v.contactId == contactId).toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    final medications = context.medications
        .where((m) => m.contactId == contactId)
        .toList();
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit contact',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () =>
                context.push<void>(ContactFormPage(contact: contact)),
          ),
          IconButton(
            tooltip: 'Delete contact',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _delete(context, contact, visits.length),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          Row(
            children: [
              TintedIcon(contactIcon(contact.kind), size: 72),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contact.name, style: context.text.headlineSmall),
                    Text(
                      contact.specialty.isEmpty
                          ? contact.kind.label
                          : contact.specialty,
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Card(
            child: Column(
              children: [
                for (final (icon, value) in [
                  (Icons.phone_outlined, contact.phone),
                  (Icons.place_outlined, contact.address),
                ])
                  if (value.isNotEmpty)
                    ListTile(
                      leading: Icon(icon),
                      title: Text(value),
                      trailing: const Icon(Icons.copy_rounded, size: 18),
                      onTap: () => _copy(context, value),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () =>
                context.push<void>(VisitFormPage(contactId: contact.id)),
            icon: const Icon(Icons.event_rounded),
            label: const Text('Plan a visit'),
          ),
          if (medications.isNotEmpty) const SectionHeader('Prescribed'),
          for (final med in medications)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InfoRow(
                leading: PillArt.of(med),
                title: '${med.name} ${med.strength}',
                subtitle: context.personName(med.personId),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    context.push<void>(MedicationPage(medicationId: med.id)),
              ),
            ),
          if (visits.isNotEmpty) const SectionHeader('Visits'),
          for (final visit in visits)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: VisitCard(visit: visit),
            ),
        ],
      ),
    );
  }
}
