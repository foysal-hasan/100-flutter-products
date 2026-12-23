import 'package:budgetbee/core/core.dart';

import '../../domain/budget.dart';
import '../../domain/money.dart';
import '../budget_context.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/envelope_visuals.dart';
import '../widgets/kit.dart';
import 'income_page.dart';

/// Distributes the month's money over the envelopes. Nothing is stored until
/// the draft is saved.
class AssignPage extends StatefulWidget {
  const AssignPage({super.key, required this.month});

  final DateTime month;

  @override
  State<AssignPage> createState() => _AssignPageState();
}

class _AssignPageState extends State<AssignPage> {
  final _fields = <String, TextEditingController>{};
  AssignStrategy? _strategy;

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    super.dispose();
  }

  TextEditingController _field(EnvelopeStatus status) => _fields.putIfAbsent(
    status.envelope.id,
    () => TextEditingController(text: status.assigned.toStringAsFixed(2)),
  );

  double _draft(EnvelopeStatus status) => MoneyField.parse(_field(status).text);

  void _suggest(BudgetBook book, AssignStrategy strategy) {
    final amounts = suggestAssignments(book, widget.month, strategy);
    setState(() {
      _strategy = strategy;
      for (final MapEntry(:key, :value) in amounts.entries) {
        _fields[key]?.text = value.toStringAsFixed(2);
      }
    });
  }

  Future<void> _save(List<EnvelopeStatus> statuses) async {
    final changed = statuses.where((s) => _draft(s) != s.assigned).toList();
    final amounts = {for (final s in changed) s.envelope.id: _draft(s)};
    if (changed.isNotEmpty) {
      await Future.wait([
        for (final MapEntry(:key, :value) in amounts.entries)
          context.assign(key, widget.month, value),
      ]);
    }
    if (!mounted) return;
    context
      ..pop<void>()
      ..toast(
        changed.isEmpty
            ? 'Nothing changed'
            : 'Updated ${changed.length} envelopes',
      );
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final budget = book.month(widget.month);
    final statuses = budget.active;
    final pool = roundCents(
      budget.readyToAssign -
          sumMoney(statuses.map((s) => _draft(s) - s.assigned)),
    );
    final symbol = context.watch<PrefsCubit>().state.symbol;
    return FormPage(
      title: 'Assign ${Fmt.pattern('MMMM', widget.month)}',
      actions: [
        IconButton(
          tooltip: 'Income',
          onPressed: () => context.push<void>(const IncomePage()),
          icon: const Icon(Icons.savings_outlined),
        ),
        const SizedBox(width: 4),
      ],
      header: Row(
        children: [
          Expanded(
            child: Text(
              pool < 0 ? 'Assigned too much' : 'Left to assign',
              style: context.text.bodyLarge,
            ),
          ),
          Text(
            context.money(pool.abs()),
            style: context.text.titleLarge?.copyWith(
              color: pool < 0 ? context.colors.error : null,
            ),
          ),
        ],
      ),
      submitLabel: 'Save assignments',
      onSubmit: () => _save(statuses),
      children: [
        Text(
          'Fill from money still unassigned, essentials first',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        ChoiceChips<AssignStrategy?>(
          values: AssignStrategy.values,
          selected: _strategy,
          labelOf: (s) => s!.label,
          onSelected: (s) => _suggest(book, s!),
        ),
        ListCard(
          indent: 66,
          children: [
            for (final status in statuses)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Row(
                  spacing: 12,
                  children: [
                    IconBadge(
                      iconFor(status.envelope),
                      color: toneOf(context, status.envelope),
                      size: 40,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            status.envelope.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                          Text(
                            'Plan ${context.money(status.envelope.limit, exact: false)}'
                            '${status.carried > 0 ? ' · ${context.money(status.carried, exact: false)} carried' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 118,
                      child: TextFormField(
                        key: ValueKey('assign_${status.envelope.id}'),
                        controller: _field(status),
                        textAlign: TextAlign.end,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() => _strategy = null),
                        validator: Validators.number(
                          // Moving carried money out can make this negative.
                          min: status.assigned < 0 ? status.assigned : 0,
                          max: 10000000,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          prefixText: symbol,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
