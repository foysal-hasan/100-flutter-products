import 'package:pipeline_crm/core/core.dart';

import '../../domain/company.dart';
import '../../domain/contact.dart';
import '../../domain/deal.dart';
import '../widgets/deal_card.dart';
import '../widgets/people_tiles.dart';

/// Searches deals, people and companies at once.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  var _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final companies = context
        .watch<CollectionCubit<Company>>()
        .items
        .where((c) => c.matches(_query))
        .toList();
    final companyIds = {for (final c in companies) c.id};
    final deals = context
        .watch<CollectionCubit<Deal>>()
        .items
        .where(
          (d) =>
              d.title.toLowerCase().contains(_query.toLowerCase()) ||
              companyIds.contains(d.companyId),
        )
        .toList();
    final contacts = context
        .watch<CollectionCubit<Contact>>()
        .items
        .where((c) => c.matches(_query) || companyIds.contains(c.companyId))
        .toList();
    final total = companies.length + deals.length + contacts.length;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        toolbarHeight: 68,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: (q) => setState(() => _query = q.trim()),
            decoration: InputDecoration(
              hintText: 'Deals, people, companies',
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
        ),
      ),
      body: _query.length < 2
          ? const EmptyState(
              icon: Icons.manage_search_rounded,
              title: 'Search everything',
              message: 'Type at least two letters.',
            )
          : total == 0
          ? EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No match for "$_query"',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              children: [
                if (deals.isNotEmpty) ...[
                  SectionHeader('Deals (${deals.length})'),
                  RowGroup(children: [for (final d in deals) DealRow(d)]),
                ],
                if (contacts.isNotEmpty) ...[
                  SectionHeader('People (${contacts.length})'),
                  RowGroup(
                    children: [for (final c in contacts) ContactTile(c)],
                  ),
                ],
                if (companies.isNotEmpty) ...[
                  SectionHeader('Companies (${companies.length})'),
                  RowGroup(
                    children: [for (final c in companies) CompanyTile(c)],
                  ),
                ],
              ],
            ),
    );
  }
}
