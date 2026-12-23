import 'package:flutter/services.dart';
import 'package:subtrack/core/core.dart';

import '../../domain/money.dart';
import '../../domain/spending.dart';
import '../../domain/subscription.dart';
import '../tracker.dart';
import '../widgets/kit.dart';
import '../widgets/subscription_tile.dart';
import 'catalogue_page.dart';

class SubscriptionsPage extends StatefulWidget {
  const SubscriptionsPage({super.key});

  @override
  State<SubscriptionsPage> createState() => _SubscriptionsPageState();
}

class _SubscriptionsPageState extends State<SubscriptionsPage> {
  final _search = TextEditingController();
  SubscriptionStatus? _status;
  SubscriptionCategory? _category;
  SubscriptionSort _sort = SubscriptionSort.next;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _status = null;
    _category = null;
  });

  Future<void> _export(List<Subscription> items) async {
    await Clipboard.setData(
      ClipboardData(text: subscriptionsToCsv(items, DateTime.now())),
    );
    if (mounted) context.toast('Copied ${items.length} subscriptions as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watchAll<Subscription>();
    final visible = findSubscriptions(
      all,
      DateTime.now(),
      query: _search.text,
      status: _status,
      category: _category,
      sort: _sort,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscriptions'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: visible.isEmpty ? null : () => _export(visible),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          PopupMenuButton<SubscriptionSort>(
            tooltip: 'Sort',
            initialValue: _sort,
            icon: const Icon(Icons.swap_vert_rounded),
            onSelected: (s) => setState(() => _sort = s),
            itemBuilder: (_) => [
              for (final s in SubscriptionSort.values)
                PopupMenuItem(value: s, child: Text(s.label)),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_subscription',
        onPressed: () => context.push<void>(const CataloguePage()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
      body: CollectionView<Subscription>(
        empty: const EmptyState(
          icon: Icons.layers_outlined,
          title: 'No subscriptions',
          message: 'Add the first one with the button below.',
        ),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.only(top: 4, bottom: 96),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SearchField(
                controller: _search,
                hint: 'Search by name',
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(height: 10),
            ChoiceChips<SubscriptionStatus?>(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              values: const [null, ...SubscriptionStatus.values],
              selected: _status,
              labelOf: (v) => v == null
                  ? 'All ${all.length}'
                  : '${v.label} ${all.where((s) => s.state == v).length}',
              onSelected: (v) => setState(() => _status = v),
            ),
            const SizedBox(height: 8),
            ChoiceChips<SubscriptionCategory?>(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              values: [
                null,
                for (final c in SubscriptionCategory.values)
                  if (all.any((s) => s.category == c)) c,
              ],
              selected: _category,
              labelOf: (v) => v?.label ?? 'Every category',
              onSelected: (v) => setState(() => _category = v),
            ),
            if (visible.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'Nothing matches',
                actionLabel: 'Clear filters',
                onAction: _clear,
              )
            else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
                child: Text(
                  '${_sort.label} · ${context.money(sumMoney(visible.where((s) => s.isActive).map((s) => s.yearlyCost)), decimals: 0)} a year',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ListCard(
                  indent: 72,
                  children: [
                    for (final s in visible)
                      SubscriptionTile(
                        subscription: s,
                        caption: _sort == SubscriptionSort.paid
                            ? '${context.money(s.paidUntil(DateTime.now()))} paid so far'
                            : null,
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
