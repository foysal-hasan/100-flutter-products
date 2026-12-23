import 'package:invoicely/core/core.dart';

import '../../domain/estimate.dart';
import '../../domain/invoice.dart';
import '../../domain/money.dart';
import '../../domain/recurring.dart';
import '../books.dart';
import '../widgets/document_tiles.dart';
import '../widgets/kit.dart';
import 'estimate_edit_page.dart';
import 'invoice_edit_page.dart';
import 'recurring_edit_page.dart';

enum _Section { invoices, estimates, recurring }

class BillingPage extends StatefulWidget {
  const BillingPage({super.key});

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  _Section _section = _Section.invoices;

  @override
  Widget build(BuildContext context) {
    final (label, page) = switch (_section) {
      _Section.invoices => ('New invoice', const InvoiceEditPage()),
      _Section.estimates => ('New estimate', const EstimateEditPage()),
      _Section.recurring => ('New schedule', const RecurringEditPage()),
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Billing')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'new_document',
        onPressed: () => context.push<void>(page),
        icon: const Icon(Icons.add_rounded),
        label: Text(label),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<_Section>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: _Section.invoices,
                    label: Text('Invoices'),
                  ),
                  ButtonSegment(
                    value: _Section.estimates,
                    label: Text('Estimates'),
                  ),
                  ButtonSegment(
                    value: _Section.recurring,
                    label: Text('Recurring'),
                  ),
                ],
                selected: {_section},
                onSelectionChanged: (v) => setState(() => _section = v.first),
              ),
            ),
          ),
          Expanded(
            child: switch (_section) {
              _Section.invoices => const _Invoices(),
              _Section.estimates => const _Estimates(),
              _Section.recurring => const _Recurring(),
            },
          ),
        ],
      ),
    );
  }
}

class _Invoices extends StatefulWidget {
  const _Invoices();

  @override
  State<_Invoices> createState() => _InvoicesState();
}

class _InvoicesState extends State<_Invoices> {
  final _search = TextEditingController();
  InvoiceStatus? _status;
  InvoiceSort _sort = InvoiceSort.newest;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CollectionView<Invoice>(
    empty: const EmptyState(
      icon: Icons.description_outlined,
      title: 'No invoices yet',
      message: 'Create the first one and get paid.',
    ),
    builder: (context, _) {
      final all = context.watchInvoices();
      final visible = findInvoices(
        all,
        clientName: context.companyOf,
        query: _search.text,
        status: _status,
        sort: _sort,
      );
      final total = sumMoney(visible.map((v) => v.total));
      return ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SearchField(
              controller: _search,
              hint: 'Client or number',
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 10),
          ChoiceChips<InvoiceStatus?>(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            values: [
              null,
              for (final s in InvoiceStatus.values)
                if (all.any((v) => v.status == s)) s,
            ],
            selected: _status,
            labelOf: (s) => s == null
                ? 'All ${all.length}'
                : '${s.label} ${all.where((v) => v.status == s).length}',
            onSelected: (s) => setState(() => _status = s),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 8, 2),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${visible.length} invoices · ${context.money(total)}',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
                PopupMenuButton<InvoiceSort>(
                  tooltip: 'Sort',
                  initialValue: _sort,
                  onSelected: (s) => setState(() => _sort = s),
                  itemBuilder: (_) => [
                    for (final s in InvoiceSort.values)
                      PopupMenuItem(value: s, child: Text(s.label)),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      spacing: 4,
                      children: [
                        const Icon(Icons.swap_vert_rounded, size: 18),
                        Text(_sort.label, style: context.text.labelLarge),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (visible.isEmpty)
            EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No matching invoices',
              actionLabel: 'Clear filters',
              onAction: () => setState(() {
                _search.clear();
                _status = null;
              }),
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ListCard(
                indent: 28,
                children: [for (final v in visible) InvoiceTile(view: v)],
              ),
            ),
        ],
      );
    },
  );
}

class _Estimates extends StatelessWidget {
  const _Estimates();

  @override
  Widget build(BuildContext context) => CollectionView<Estimate>(
    empty: const EmptyState(
      icon: Icons.request_quote_outlined,
      title: 'No estimates yet',
      message: 'Agree on a price first, then invoice it in one tap.',
    ),
    builder: (context, estimates) {
      final now = DateTime.now();
      final rate = winRate(estimates);
      final open = estimates
          .where((e) => e.statusOn(now) == EstimateStatus.sent)
          .toList();
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Awaiting reply',
                  value: context.money(
                    sumMoney(open.map((e) => e.totals.total)),
                    decimals: 0,
                  ),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Accepted so far',
                  value: rate == null ? 'No replies' : Fmt.percent(rate),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListCard(
            indent: 28,
            children: [for (final e in estimates) EstimateTile(estimate: e)],
          ),
        ],
      );
    },
  );
}

class _Recurring extends StatelessWidget {
  const _Recurring();

  @override
  Widget build(BuildContext context) => CollectionView<RecurringInvoice>(
    empty: const EmptyState(
      icon: Icons.event_repeat_rounded,
      title: 'No schedules yet',
      message: 'Bill retainers and subscriptions without retyping them.',
    ),
    builder: (context, schedules) {
      final now = DateTime.now();
      final yearly = sumMoney(
        schedules.where((r) => !r.paused).map((r) => r.yearlyValue),
      );
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
        children: [
          Notice(
            'Active schedules are worth ${context.money(yearly)} a year. Drafts appear on the home tab when they are due.',
            icon: Icons.event_repeat_rounded,
          ),
          const SizedBox(height: 14),
          ListCard(
            indent: 28,
            children: [
              for (final r in schedules)
                DocumentTile(
                  title: r.title,
                  subtitle:
                      '${context.companyOf(r.clientId)} · next ${Fmt.dayMonth(r.nextOn)}',
                  amount: context.money(r.totals.total),
                  status: r.paused
                      ? 'Paused'
                      : r.isReady(now)
                      ? 'Ready'
                      : r.cadence.label,
                  tone: r.paused
                      ? context.colors.onSurfaceVariant
                      : r.isReady(now)
                      ? context.colors.tertiary
                      : context.colors.primary,
                  onTap: () =>
                      context.push<void>(RecurringEditPage(existing: r)),
                ),
            ],
          ),
        ],
      );
    },
  );
}
