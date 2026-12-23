import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../desk.dart';
import 'customer_form_page.dart';
import 'customer_page.dart';
import '../widgets/tone.dart';

enum _Sort {
  name('Name'),
  open('Open tickets'),
  newest('Newest');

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
  Plan? _plan;
  _Sort _sort = _Sort.name;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    int open(Customer c) =>
        desk.tickets.where((t) => t.customerId == c.id && !t.isSolved).length;
    final query = _search.text.trim().toLowerCase();
    final visible =
        desk.customers
            .where(
              (c) =>
                  (_plan == null || c.plan == _plan) &&
                  '${c.name} ${c.company} ${c.email}'.toLowerCase().contains(
                    query,
                  ),
            )
            .toList()
          ..sort(
            (a, b) => switch (_sort) {
              _Sort.name => a.name.compareTo(b.name),
              _Sort.open => open(b).compareTo(open(a)),
              _Sort.newest => b.since.compareTo(a.since),
            },
          );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: [
          PopupMenuButton<_Sort>(
            tooltip: 'Sort',
            icon: const Icon(Icons.swap_vert_rounded),
            initialValue: _sort,
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              for (final s in _Sort.values)
                PopupMenuItem(value: s, child: Text(s.label)),
            ],
          ),
          IconButton(
            tooltip: 'Add customer',
            onPressed: () => context.push<String>(const CustomerFormPage()),
            icon: const Icon(Icons.person_add_alt_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SearchField(
              controller: _search,
              hint: 'Name, company or email',
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<Plan?>(
            values: const [null, ...Plan.values],
            selected: _plan,
            labelOf: (p) => p?.label ?? 'All plans',
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onSelected: (p) => setState(() => _plan = p),
          ),
          const SizedBox(height: Gap.sm),
          Expanded(
            child: CollectionView<Customer>(
              builder: (context, _) => visible.isEmpty
                  ? EmptyState(
                      icon: Icons.person_search_outlined,
                      title: 'No customers found',
                      message: 'Try another name or plan.',
                      actionLabel: 'Clear filters',
                      onAction: () => setState(() {
                        _search.clear();
                        _plan = null;
                      }),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: visible.length,
                      separatorBuilder: (_, _) => const Divider(indent: 60),
                      itemBuilder: (context, i) {
                        final c = visible[i];
                        final count = open(c);
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Avatar(c.name),
                          title: Text(c.name),
                          subtitle: Text(
                            c.company,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            spacing: 4,
                            children: [
                              Pill(
                                c.plan.label,
                                color: context.tone(c.plan.color),
                              ),
                              Text(
                                count == 0 ? 'None open' : '$count open',
                                style: context.text.bodySmall?.copyWith(
                                  color: count == 0
                                      ? context.colors.onSurfaceVariant
                                      : context.colors.primary,
                                ),
                              ),
                            ],
                          ),
                          onTap: () =>
                              context.push<void>(CustomerPage(id: c.id)),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
