import 'package:timesheet_pro/core/core.dart';

import '../../domain/expense.dart';
import '../../domain/invoice.dart';
import '../../domain/project.dart';
import '../../domain/time_entry.dart';
import '../widgets/entry_tile.dart';
import '../widgets/invoice_tile.dart';
import '../work_context.dart';
import 'client_form_page.dart';
import 'new_invoice_page.dart';
import 'project_form_page.dart';
import 'project_page.dart';

/// Contact details, projects and billing history of a client.
class ClientPage extends StatelessWidget {
  const ClientPage({super.key, required this.clientId});

  final String clientId;

  /// Clients with projects or invoices are kept for the records.
  void _delete(BuildContext context, Client client) {
    final hasHistory =
        context.read<CollectionCubit<Project>>().items.any(
          (p) => p.clientId == clientId,
        ) ||
        context.read<CollectionCubit<Invoice>>().items.any(
          (i) => i.clientId == clientId,
        );
    if (hasHistory) {
      return context.toast('Clients with projects or invoices are kept');
    }
    final cubit = context.read<CollectionCubit<Client>>()..remove(clientId);
    context
      ..undoable('${client.name} removed', () => cubit.add(client))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final client = context.find<Client>(clientId);
    if (client == null) return Scaffold(appBar: AppBar());
    final projects = context
        .all<Project>()
        .where((p) => p.clientId == clientId)
        .toList();
    final entries = context.all<TimeEntry>();
    final invoices =
        context.all<Invoice>().where((i) => i.clientId == clientId).toList()
          ..sort((a, b) => b.number.compareTo(a.number));
    final work = BillableWork(
      client: client,
      projects: projects,
      entries: entries,
      expenses: context.all<Expense>(),
    );
    final unbilled = work
        .lines(context.prefs.rounding)
        .fold(0, (sum, l) => sum + l.cents);
    final open = invoices
        .where((i) => i.stage == InvoiceStage.sent)
        .fold(0, (sum, i) => sum + i.totalCents);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit client',
            onPressed: () => context.push<void>(ClientFormPage(client: client)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete client',
            onPressed: () => _delete(context, client),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Row(
            children: [
              Avatar(client.name, size: 60),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(client.name, style: context.text.headlineSmall),
                    Text(
                      [
                        for (final line in [
                          client.contact,
                          client.email,
                          client.address,
                        ])
                          if (line.isNotEmpty) line,
                      ].join('\n'),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Unbilled',
                  value: context.money(unbilled),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Awaiting payment',
                  value: context.money(open),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: work.isEmpty
                ? null
                : () => context.push<void>(NewInvoicePage(clientId: clientId)),
            icon: const Icon(Icons.receipt_long_rounded),
            label: Text(
              work.isEmpty ? 'Everything is invoiced' : 'Create invoice',
            ),
          ),
          SectionHeader(
            'Projects',
            actionLabel: 'Add',
            onAction: () =>
                context.push<void>(ProjectFormPage(clientId: clientId)),
          ),
          if (projects.isEmpty)
            const AppCard(child: Text('No projects yet'))
          else
            ListCard(
              children: [
                for (final p in projects)
                  ListTile(
                    leading: Icon(
                      Icons.circle,
                      size: 14,
                      color: Color(p.color),
                    ),
                    title: Text(p.name),
                    subtitle: p.archived ? const Text('Archived') : null,
                    trailing: Text(
                      formatHours(
                        totalTime(entries.where((e) => e.projectId == p.id)),
                      ),
                    ),
                    onTap: () =>
                        context.push<void>(ProjectPage(projectId: p.id)),
                  ),
              ],
            ),
          const SectionHeader('Invoices'),
          if (invoices.isEmpty)
            const AppCard(child: Text('No invoices yet'))
          else
            ListCard(children: [for (final i in invoices) InvoiceTile(i)]),
        ],
      ),
    );
  }
}
