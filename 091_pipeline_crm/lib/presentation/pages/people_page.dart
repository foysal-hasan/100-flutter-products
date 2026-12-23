import 'package:pipeline_crm/core/core.dart';

import '../../domain/company.dart';
import '../../domain/contact.dart';
import '../../domain/deal.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/deal_card.dart';
import '../widgets/lookups.dart';
import '../widgets/people_tiles.dart';
import 'company_form_page.dart';
import 'contact_form_page.dart';

enum _Standing {
  all('All'),
  customers('Customers'),
  prospects('Prospects');

  const _Standing(this.label);

  final String label;
}

/// Contacts and companies behind one search field.
class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key});

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  final _search = TextEditingController();
  var _query = '';
  var _showCompanies = false;
  var _standing = _Standing.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() {
      _query = '';
      _standing = _Standing.all;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('People')),
    floatingActionButton: context.access.canCreate
        ? FloatingActionButton.extended(
            heroTag: 'new_person',
            onPressed: () => context.push<String>(
              _showCompanies
                  ? const CompanyFormPage()
                  : const ContactFormPage(),
            ),
            icon: const Icon(Icons.add_rounded),
            label: Text(_showCompanies ? 'Company' : 'Contact'),
          )
        : null,
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: false, label: Text('Contacts')),
            ButtonSegment(value: true, label: Text('Companies')),
          ],
          selected: {_showCompanies},
          onSelectionChanged: (s) => setState(() => _showCompanies = s.first),
        ),
        const SizedBox(height: 12),
        SearchField(
          controller: _search,
          hint: _showCompanies
              ? 'Name, industry or city'
              : 'Name, role or company',
          onChanged: (q) => setState(() => _query = q.trim()),
        ),
        const SizedBox(height: 12),
        ChoiceChips<_Standing>(
          values: _Standing.values,
          selected: _standing,
          labelOf: (s) => s.label,
          onSelected: (s) => setState(() => _standing = s),
        ),
        const SizedBox(height: 14),
        if (_showCompanies) _companies() else _contacts(),
      ],
    ),
  );

  bool _hasStanding(String companyId, List<Deal> deals) {
    if (_standing == _Standing.all) return true;
    return AccountSummary(companyId, deals).isCustomer ==
        (_standing == _Standing.customers);
  }

  Widget _nothing() => EmptyState(
    icon: Icons.person_search_rounded,
    title: 'Nothing found',
    message: 'Try another spelling or fewer filters.',
    actionLabel: 'Clear filters',
    onAction: _clear,
  );

  Widget _companies() => CollectionView<Company>(
    builder: (context, all) {
      final deals = context.watch<CollectionCubit<Deal>>().items;
      final shown =
          all
              .where((c) => c.matches(_query) && _hasStanding(c.id, deals))
              .toList()
            ..sort((a, b) => a.name.compareTo(b.name));
      if (shown.isEmpty) return _nothing();
      return RowGroup(children: [for (final c in shown) CompanyTile(c)]);
    },
  );

  Widget _contacts() => CollectionView<Contact>(
    builder: (context, all) {
      final deals = context.watch<CollectionCubit<Deal>>().items;
      final query = _query.toLowerCase();
      final shown =
          all
              .where(
                (c) =>
                    (c.matches(query) ||
                        (context.company(c.companyId)?.matches(query) ??
                            false)) &&
                    _hasStanding(c.companyId, deals),
              )
              .toList()
            ..sort((a, b) => a.name.compareTo(b.name));
      if (shown.isEmpty) return _nothing();
      return RowGroup(children: [for (final c in shown) ContactTile(c)]);
    },
  );
}
