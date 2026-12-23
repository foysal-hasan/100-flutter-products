import 'package:flutter/services.dart';
import 'package:invoicely/core/core.dart';

import '../../domain/client.dart';
import '../../domain/estimate.dart';
import '../../domain/money.dart';
import '../../domain/reports.dart';
import '../../domain/work.dart';
import '../books.dart';
import '../widgets/document_tiles.dart';
import '../widgets/kit.dart';
import 'client_edit_page.dart';
import 'invoice_edit_page.dart';
import 'time_edit_page.dart';
import 'work_page.dart';

class ClientDetailPage extends StatelessWidget {
  const ClientDetailPage({super.key, required this.id});

  final String id;

  Future<void> _copy(BuildContext context, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) context.toast('Copied $value');
  }

  @override
  Widget build(BuildContext context) {
    final client = context.watchClient(id);
    if (client == null) return const GonePage(what: 'Client');
    final summary = ClientSummary(client, context.watchInvoices());
    final estimates = context
        .watchAll<Estimate>()
        .where((e) => e.clientId == id)
        .toList();
    final time = context
        .watchAll<TimeEntry>()
        .where((t) => t.clientId == id && t.isUnbilled)
        .toList();
    final unbilled = sumMoney([
      ...time.map((t) => t.amount),
      ...context
          .watchAll<Expense>()
          .where((e) => e.clientId == id && e.isUnbilled)
          .map((e) => e.amount),
    ]);
    final canDelete = summary.invoices.isEmpty && estimates.isEmpty;
    final days = summary.averageDaysToPay;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit client',
            onPressed: () =>
                context.push<void>(ClientEditPage(existing: client)),
            icon: const Icon(Icons.edit_outlined),
          ),
          if (canDelete)
            IconButton(
              tooltip: 'Delete client',
              onPressed: () => context
                ..pop<void>()
                ..removeWithUndo<Client>(client, '${client.company} deleted'),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: 4),
        ],
      ),
      bottomNavigationBar: BottomBar(
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.push<void>(TimeEditPage(clientId: id)),
                child: const Text('Log time'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () =>
                    context.push<void>(InvoiceEditPage(clientId: id)),
                child: const Text('New invoice'),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Row(
            spacing: 14,
            children: [
              Avatar(client.company, size: 60),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(client.company, style: context.text.titleLarge),
                    Text(client.name, style: context.text.bodyLarge),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              for (final (label, value, color) in [
                (
                  summary.isLate ? 'Owed, late' : 'Owed',
                  context.money(summary.outstanding, decimals: 0),
                  summary.isLate ? context.colors.error : null,
                ),
                (
                  'Paid in total',
                  context.money(summary.paid, decimals: 0),
                  null,
                ),
                ('Pays within', days == null ? 'New' : '$days days', null),
              ])
                Expanded(
                  child: StatTile(label: label, value: value, color: color),
                ),
            ],
          ),
          if (unbilled > 0) ...[
            const SizedBox(height: 14),
            Notice(
              '${context.money(unbilled)} of work is not billed yet',
              icon: Icons.timelapse_rounded,
              onTap: () => context.push<void>(InvoiceEditPage(clientId: id)),
            ),
          ],
          const SectionHeader('Contact'),
          ListCard(
            children: [
              InfoRow(
                label: 'Email',
                value: client.email,
                onTap: () => _copy(context, client.email),
              ),
              if (client.phone.isNotEmpty)
                InfoRow(
                  label: 'Phone',
                  value: client.phone,
                  onTap: () => _copy(context, client.phone),
                ),
              if (client.address.isNotEmpty)
                InfoRow(label: 'Address', value: client.address),
              InfoRow(
                label: 'Terms',
                value:
                    '${client.termDays} days, ${context.money(client.hourlyRate)} an hour',
              ),
            ],
          ),
          if (summary.invoices.isNotEmpty) ...[
            const SectionHeader('Invoices'),
            ListCard(
              indent: 28,
              children: [
                for (final v in summary.invoices)
                  InvoiceTile(view: v, showClient: false),
              ],
            ),
          ],
          if (estimates.isNotEmpty) ...[
            const SectionHeader('Estimates'),
            ListCard(
              indent: 28,
              children: [for (final e in estimates) EstimateTile(estimate: e)],
            ),
          ],
          if (time.isNotEmpty) ...[
            const SectionHeader('Unbilled time'),
            ListCard(children: [for (final t in time) TimeTile(entry: t)]),
          ],
        ],
      ),
    );
  }
}
