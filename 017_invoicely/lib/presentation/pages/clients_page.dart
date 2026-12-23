import 'package:invoicely/core/core.dart';

import '../../domain/client.dart';
import '../../domain/reports.dart';
import '../books.dart';
import '../widgets/kit.dart';
import 'client_detail_page.dart';
import 'client_edit_page.dart';

enum _ClientSort {
  owed('Owes most'),
  revenue('Paid most'),
  name('Name');

  const _ClientSort(this.label);

  final String label;
}

class ClientsPage extends StatefulWidget {
  const ClientsPage({super.key});

  @override
  State<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends State<ClientsPage> {
  final _search = TextEditingController();
  _ClientSort _sort = _ClientSort.owed;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Clients')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_client',
      onPressed: () => context.push<void>(const ClientEditPage()),
      icon: const Icon(Icons.person_add_alt_1_rounded),
      label: const Text('New client'),
    ),
    body: CollectionView<Client>(
      empty: const EmptyState(
        icon: Icons.people_outline_rounded,
        title: 'No clients yet',
        message: 'Add who you work for, then bill them.',
      ),
      builder: (context, clients) {
        final invoices = context.watchInvoices();
        final summaries =
            [
              for (final c in clients)
                if (c.matches(_search.text)) ClientSummary(c, invoices),
            ]..sort(
              (a, b) => switch (_sort) {
                _ClientSort.owed => b.outstanding.compareTo(a.outstanding),
                _ClientSort.revenue => b.paid.compareTo(a.paid),
                _ClientSort.name => a.client.company.compareTo(
                  b.client.company,
                ),
              },
            );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
          children: [
            SearchField(
              controller: _search,
              hint: 'Company, person or email',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            ChoiceChips<_ClientSort>(
              values: _ClientSort.values,
              selected: _sort,
              labelOf: (s) => s.label,
              onSelected: (s) => setState(() => _sort = s),
            ),
            const SizedBox(height: 14),
            if (summaries.isEmpty)
              EmptyState(
                icon: Icons.person_search_rounded,
                title: 'No such client',
                actionLabel: 'Clear search',
                onAction: () => setState(_search.clear),
              )
            else
              ListCard(
                indent: 72,
                children: [for (final s in summaries) _ClientTile(summary: s)],
              ),
          ],
        );
      },
    ),
  );
}

class _ClientTile extends StatelessWidget {
  const _ClientTile({required this.summary});

  final ClientSummary summary;

  @override
  Widget build(BuildContext context) {
    final client = summary.client;
    final owed = summary.outstanding;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      leading: Avatar(client.company, size: 44),
      title: Text(client.company, maxLines: 1, overflow: TextOverflow.ellipsis),
      titleTextStyle: context.text.titleSmall,
      subtitle: Text(client.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            context.money(owed > 0 ? owed : summary.paid, decimals: 0),
            style: context.text.titleSmall?.copyWith(
              color: summary.isLate ? context.colors.error : null,
            ),
          ),
          Text(
            summary.isLate
                ? 'late'
                : owed > 0
                ? 'owed'
                : 'paid in total',
            style: context.text.bodySmall?.copyWith(
              color: summary.isLate
                  ? context.colors.error
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      onTap: () => context.push<void>(ClientDetailPage(id: client.id)),
    );
  }
}
