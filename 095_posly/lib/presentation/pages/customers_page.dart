import 'package:posly/core/core.dart';

import '../../domain/customer.dart';
import '../../domain/sale.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/tone_pill.dart';
import 'customer_form_page.dart';
import 'customer_page.dart';

enum _Sort {
  name('Name'),
  points('Most points'),
  spent('Best customers');

  const _Sort(this.label);

  final String label;
}

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final _search = TextEditingController();
  var _query = '';
  var _sort = _Sort.name;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Customers')),
    floatingActionButton: FloatingActionButton.extended(
      heroTag: 'new_customer',
      onPressed: () => context.push<String>(const CustomerFormPage()),
      icon: const Icon(Icons.person_add_alt_rounded),
      label: const Text('Customer'),
    ),
    body: CollectionView<Customer>(
      empty: const EmptyState(
        icon: Icons.groups_outlined,
        title: 'No customers yet',
        message: 'Add regulars to collect loyalty points.',
      ),
      builder: (context, customers) {
        final sales = context.watch<CollectionCubit<Sale>>().items;
        final stats = {
          for (final c in customers) c.id: CustomerStats(c.id, sales),
        };
        final visible = customers.where((c) => c.matches(_query)).toList()
          ..sort(
            (a, b) => switch (_sort) {
              _Sort.name => a.name.compareTo(b.name),
              _Sort.points => b.points.compareTo(a.points),
              _Sort.spent => stats[b.id]!.spentCents.compareTo(
                stats[a.id]!.spentCents,
              ),
            },
          );
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            SearchField(
              controller: _search,
              hint: 'Name or phone',
              onChanged: (q) => setState(() => _query = q.trim()),
            ),
            const SizedBox(height: 10),
            ChoiceChips<_Sort>(
              values: _Sort.values,
              selected: _sort,
              labelOf: (s) => s.label,
              onSelected: (s) => setState(() => _sort = s),
            ),
            const SizedBox(height: 14),
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.person_search_rounded,
                title: 'Nobody found',
                actionLabel: 'Clear search',
                onAction: () {
                  _search.clear();
                  setState(() => _query = '');
                },
              )
            else
              RowGroup(
                children: [
                  for (final c in visible)
                    InfoTile(
                      leading: Avatar(c.name, size: 42),
                      title: c.name,
                      subtitle:
                          '${plural(stats[c.id]!.sales.length, 'visit')}, ${context.money(stats[c.id]!.spentCents)}',
                      trailing: TonePill(
                        '${c.points} pts',
                        icon: c.hasReward ? Icons.redeem_rounded : null,
                        color: c.hasReward
                            ? const Color(0xFFEA580C)
                            : const Color(0xFF64748B),
                      ),
                      onTap: () =>
                          context.push<void>(CustomerPage(customerId: c.id)),
                    ),
                ],
              ),
          ],
        );
      },
    ),
  );
}
