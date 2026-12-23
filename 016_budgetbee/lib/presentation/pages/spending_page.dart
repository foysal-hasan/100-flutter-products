import 'package:budgetbee/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/envelope.dart';
import '../../domain/money.dart';
import '../../domain/spend.dart';
import '../budget_context.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/kit.dart';
import '../widgets/spend_tile.dart';
import 'payees_page.dart';
import 'spend_edit_page.dart';

class SpendingPage extends StatefulWidget {
  const SpendingPage({super.key});

  @override
  State<SpendingPage> createState() => _SpendingPageState();
}

class _SpendingPageState extends State<SpendingPage> {
  final _search = TextEditingController();
  SpendFilter _filter = const SpendFilter();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() => _filter = const SpendFilter());
  }

  Future<void> _openFilter() async {
    final next = await context.sheet<SpendFilter>(
      (_) => FilterSheet(filter: _filter),
    );
    if (next != null) setState(() => _filter = next);
  }

  Future<void> _export(List<Spend> spends, List<Envelope> envelopes) async {
    final csv = spendsToCsv(
      spends,
      (id) => envelopes.where((e) => e.id == id).firstOrNull?.name ?? 'Removed',
    );
    await Clipboard.setData(ClipboardData(text: csv));
    if (mounted) context.toast('Copied ${spends.length} expenses as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final envelopes = context.watchAll<Envelope>();
    final visible = _filter.apply(context.watchAll<Spend>(), DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spending'),
        actions: [
          IconButton(
            tooltip: 'Payees',
            onPressed: () => context.push<void>(const PayeesPage()),
            icon: const Icon(Icons.storefront_outlined),
          ),
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: visible.isEmpty
                ? null
                : () => _export(visible, envelopes),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: envelopes.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: 'log_spend',
              onPressed: () => context.push<void>(const SpendEditPage()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Log spending'),
            ),
      body: CollectionView<Spend>(
        empty: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'No spending yet',
          message: envelopes.isEmpty
              ? 'Create an envelope on the budget tab first.'
              : 'Log a purchase to see it here.',
        ),
        builder: (context, _) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: SearchField(
                      controller: _search,
                      hint: 'Payee or note',
                      onChanged: (v) =>
                          setState(() => _filter = _filter.withQuery(v)),
                    ),
                  ),
                  IconButton.outlined(
                    tooltip: 'Filter and sort',
                    onPressed: _openFilter,
                    style: IconButton.styleFrom(
                      fixedSize: const Size.square(50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      side: BorderSide(color: context.colors.outlineVariant),
                    ),
                    icon: Badge.count(
                      count: _filter.activeCount,
                      isLabelVisible: _filter.activeCount > 0,
                      child: const Icon(Icons.tune_rounded),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Nothing matches',
                      message: 'Try another word or fewer filters.',
                      actionLabel: 'Clear filters',
                      onAction: _clear,
                    )
                  : _SpendList(
                      spends: visible,
                      envelopes: envelopes,
                      grouped: _filter.sort != SpendSort.largest,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpendList extends StatelessWidget {
  const _SpendList({
    required this.spends,
    required this.envelopes,
    required this.grouped,
  });

  final List<Spend> spends;
  final List<Envelope> envelopes;
  final bool grouped;

  @override
  Widget build(BuildContext context) {
    final sections = <(String, List<Spend>)>[];
    for (final spend in spends) {
      final title = grouped ? _dayLabel(spend.date) : 'Largest first';
      if (sections.isEmpty || sections.last.$1 != title) {
        sections.add((title, []));
      }
      sections.last.$2.add(spend);
    }
    final total = context.money(sumMoney(spends.map((s) => s.amount)));
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
      itemCount: sections.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Text(
            '${spends.length} expenses · $total',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          );
        }
        final (title, items) = sections[index - 1];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
              child: Row(
                children: [
                  Expanded(child: Text(title, style: context.text.titleSmall)),
                  if (grouped)
                    Text(
                      context.money(sumMoney(items.map((s) => s.amount))),
                      style: context.text.bodySmall,
                    ),
                ],
              ),
            ),
            ListCard(
              indent: 70,
              children: [
                for (final s in items)
                  SpendTile(spend: s, envelopes: envelopes, showDate: !grouped),
              ],
            ),
          ],
        );
      },
    );
  }

  static String _dayLabel(DateTime date) =>
      switch (daysBetween(date, DateTime.now())) {
        0 => 'Today',
        1 => 'Yesterday',
        _ => Fmt.weekday(date),
      };
}
