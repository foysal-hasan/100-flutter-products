import 'package:posly/core/core.dart';

import '../../domain/customer.dart';
import '../../domain/sale.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import '../widgets/ticket_parts.dart';
import '../widgets/tone_pill.dart';
import 'drawer_page.dart';
import 'sale_page.dart';

class SalesPage extends StatefulWidget {
  const SalesPage({super.key});

  @override
  State<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends State<SalesPage> {
  final _search = TextEditingController();
  var _query = '';
  PaymentMethod? _method;
  var _refundedOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    setState(() {
      _query = '';
      _method = null;
      _refundedOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Sales'),
      actions: [
        IconButton(
          tooltip: 'Cash drawer',
          onPressed: () => context.push<void>(const DrawerPage()),
          icon: const Icon(Icons.savings_outlined),
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: CollectionView<Sale>(
      empty: const EmptyState(
        icon: Icons.receipt_long_outlined,
        title: 'No sales yet',
      ),
      builder: (context, sales) {
        final customers = context.watch<CollectionCubit<Customer>>();
        final visible =
            sales
                .where(
                  (s) =>
                      (_method == null ||
                          s.payments.any((p) => p.method == _method)) &&
                      (!_refundedOnly || s.refunds.isNotEmpty) &&
                      '${s.number} ${s.staff} ${customers.byId(s.ticket.customerId ?? '')?.name ?? ''} ${s.ticket.lines.map((l) => l.name).join(' ')}'
                          .toLowerCase()
                          .contains(_query),
                )
                .toList()
              ..sort((a, b) => b.date.compareTo(a.date));
        final days = <DateTime, List<Sale>>{};
        for (final s in visible) {
          days.putIfAbsent(s.date.dateOnly, () => []).add(s);
        }
        final entries = days.entries.toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: SearchField(
                controller: _search,
                hint: 'Number, item, customer or staff',
                onChanged: (q) =>
                    setState(() => _query = q.trim().toLowerCase()),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                spacing: 8,
                children: [
                  ChoiceChips<PaymentMethod?>(
                    values: const [null, ...PaymentMethod.values],
                    selected: _method,
                    labelOf: (m) => m?.label ?? 'All',
                    onSelected: (m) => setState(() => _method = m),
                  ),
                  FilterChip(
                    label: Text(
                      'Refunded',
                      style: TextStyle(
                        color: _refundedOnly
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    selected: _refundedOnly,
                    onSelected: (v) => setState(() => _refundedOnly = v),
                  ),
                ],
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No sales match',
                      actionLabel: 'Clear filters',
                      onAction: _clear,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: entries.length,
                      itemBuilder: (context, i) =>
                          _Day(entries[i].key, entries[i].value),
                    ),
            ),
          ],
        );
      },
    ),
  );
}

class _Day extends StatelessWidget {
  const _Day(this.day, this.sales);

  final DateTime day;
  final List<Sale> sales;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                day.isSameDay(DateTime.now()) ? 'Today' : Fmt.weekday(day),
                style: context.text.titleMedium,
              ),
            ),
            Text(
              context.money(sales.fold(0, (s, e) => s + e.netCents)),
              style: context.text.titleMedium,
            ),
          ],
        ),
      ),
      RowGroup(children: [for (final s in sales) SaleTile(s)]),
    ],
  );
}

class SaleTile extends StatelessWidget {
  const SaleTile(this.sale, {super.key, this.showDate = false});

  final Sale sale;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final first = sale.ticket.lines.firstOrNull;
    final more = sale.ticket.itemCount - (first?.quantity ?? 0);
    return InfoTile(
      onTap: () => context.push<void>(SalePage(saleId: sale.id)),
      leading: IconTile(
        sale.payments.length > 1
            ? Icons.call_split_rounded
            : sale.payments.firstOrNull?.method.icon ??
                  Icons.card_giftcard_rounded,
      ),
      title: first == null
          ? 'Sale ${sale.number}'
          : '${first.quantity} × ${first.name}${more > 0 ? ' and $more more' : ''}',
      subtitle:
          '${sale.number} · ${showDate ? Fmt.dayMonth(sale.date) : Fmt.time(sale.date)} · ${paymentLabel(sale)}',
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 4,
        children: [
          Text(
            context.money(sale.ticket.totalCents),
            style: context.text.titleSmall,
          ),
          if (sale.refunds.isNotEmpty)
            TonePill(
              sale.isRefunded ? 'Refunded' : 'Part refund',
              color: const Color(0xFFDC2626),
            ),
        ],
      ),
    );
  }
}
