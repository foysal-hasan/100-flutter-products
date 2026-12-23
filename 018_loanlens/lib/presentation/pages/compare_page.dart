import 'package:loanlens/core/core.dart';

import '../../domain/loan.dart';
import '../lens.dart';
import '../widgets/kit.dart';
import 'comparison_page.dart';
import 'offer_page.dart';

enum _OfferSort {
  saved('Last saved'),
  payment('Lowest payment'),
  cost('Lowest cost'),
  name('Name');

  const _OfferSort(this.label);

  final String label;
}

class ComparePage extends StatefulWidget {
  const ComparePage({super.key});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  static const _limit = 3;

  final _search = TextEditingController();
  final _selected = <String>['l1', 'l2'];
  _OfferSort _sort = _OfferSort.saved;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggle(String id) {
    if (!_selected.contains(id) && _selected.length == _limit) {
      context.toast('Compare up to $_limit loans at once');
      return;
    }
    setState(() {
      if (!_selected.remove(id)) _selected.add(id);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Compare')),
    body: CollectionView<Loan>(
      empty: EmptyState(
        icon: Icons.balance_rounded,
        title: 'No saved loans',
        message: 'Save offers from the calculator, then weigh them here.',
        actionLabel: 'Open calculator',
        onAction: () => AppShell.goTo(context, 0),
      ),
      builder: (context, loans) {
        final needle = _search.text.trim().toLowerCase();
        final visible = loans
            .where((l) => l.name.toLowerCase().contains(needle))
            .toList();
        switch (_sort) {
          case _OfferSort.saved:
            break;
          case _OfferSort.payment:
            visible.sort((a, b) => a.emi.compareTo(b.emi));
          case _OfferSort.cost:
            visible.sort((a, b) => a.costOfCredit.compareTo(b.costOfCredit));
          case _OfferSort.name:
            visible.sort((a, b) => a.name.compareTo(b.name));
        }
        final chosen = loans.where((l) => _selected.contains(l.id)).toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: SearchField(
                controller: _search,
                hint: 'Search saved loans',
                onChanged: (_) => setState(() {}),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: ChoiceChips<_OfferSort>(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                values: _OfferSort.values,
                selected: _sort,
                labelOf: (s) => s.label,
                onSelected: (s) => setState(() => _sort = s),
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No such loan',
                      actionLabel: 'Clear search',
                      onAction: () => setState(_search.clear),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      children: [
                        ListCard(
                          indent: 52,
                          children: [
                            for (final loan in visible)
                              _OfferTile(
                                loan: loan,
                                selected: _selected.contains(loan.id),
                                onToggle: () => _toggle(loan.id),
                              ),
                          ],
                        ),
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: chosen.length < 2
                      ? null
                      : () => context.push<void>(
                          ComparisonPage(ids: [for (final l in chosen) l.id]),
                        ),
                  child: Text(
                    chosen.length < 2
                        ? 'Tick at least two loans'
                        : 'Compare ${chosen.length} loans',
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _OfferTile extends StatelessWidget {
  const _OfferTile({
    required this.loan,
    required this.selected,
    required this.onToggle,
  });

  final Loan loan;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(OfferPage(id: loan.id)),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 14, 8),
      child: Row(
        children: [
          Checkbox(
            value: selected,
            semanticLabel: 'Compare ${loan.name}',
            onChanged: (_) => onToggle(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loan.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  '${context.money(loan.principal, decimals: 0)} · ${loan.annualRate}% · ${formatTerm(loan.months)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(context.money(loan.emi), style: context.text.titleSmall),
              Text('a month', style: context.text.bodySmall),
            ],
          ),
        ],
      ),
    ),
  );
}
