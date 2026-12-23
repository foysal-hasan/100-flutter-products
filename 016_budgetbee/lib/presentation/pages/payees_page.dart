import 'package:budgetbee/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/spend.dart';
import '../budget_context.dart';
import '../widgets/kit.dart';
import 'insights_page.dart';

enum _PayeeSort {
  total('Most spent'),
  visits('Most visits'),
  name('Name');

  const _PayeeSort(this.label);

  final String label;
}

class PayeesPage extends StatefulWidget {
  const PayeesPage({super.key});

  @override
  State<PayeesPage> createState() => _PayeesPageState();
}

class _PayeesPageState extends State<PayeesPage> {
  final _search = TextEditingController();
  _PayeeSort _sort = _PayeeSort.total;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final needle = _search.text.trim().toLowerCase();
    final payees =
        payeeStats(
          context.watchAll<Spend>(),
        ).where((p) => p.name.toLowerCase().contains(needle)).toList()..sort(
          (a, b) => switch (_sort) {
            _PayeeSort.total => b.total.compareTo(a.total),
            _PayeeSort.visits => b.spends.length.compareTo(a.spends.length),
            _PayeeSort.name => a.name.toLowerCase().compareTo(
              b.name.toLowerCase(),
            ),
          },
        );
    return Scaffold(
      appBar: AppBar(title: const Text('Payees')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: SearchField(
              controller: _search,
              hint: 'Search payees',
              onChanged: (_) => setState(() {}),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: ChoiceChips<_PayeeSort>(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              values: _PayeeSort.values,
              selected: _sort,
              labelOf: (s) => s.label,
              onSelected: (s) => setState(() => _sort = s),
            ),
          ),
          Expanded(
            child: payees.isEmpty
                ? EmptyState(
                    icon: Icons.storefront_outlined,
                    title: needle.isEmpty ? 'No payees yet' : 'No such payee',
                    actionLabel: needle.isEmpty ? null : 'Clear search',
                    onAction: () => setState(_search.clear),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    children: [
                      ListCard(
                        indent: 72,
                        children: [for (final p in payees) PayeeRow(payee: p)],
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
