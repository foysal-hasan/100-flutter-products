import 'package:budgetbee/core/core.dart';

import '../../domain/envelope.dart';
import '../../domain/spend.dart';
import '../budget_context.dart';

/// Edits a [SpendFilter] and pops the result.
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.filter});

  final SpendFilter filter;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late String? _envelopeId = widget.filter.envelopeId;
  late SpendPeriod _period = widget.filter.period;
  late SpendSort _sort = widget.filter.sort;
  late bool _uncleared = widget.filter.unclearedOnly;

  SpendFilter get _result => SpendFilter(
    query: widget.filter.query,
    envelopeId: _envelopeId,
    period: _period,
    unclearedOnly: _uncleared,
    sort: _sort,
  );

  @override
  Widget build(BuildContext context) {
    final count = _result
        .apply(context.watchAll<Spend>(), DateTime.now())
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Filter and sort', style: context.text.headlineSmall),
            ),
            TextButton(
              onPressed: () => setState(() {
                _envelopeId = null;
                _period = SpendPeriod.all;
                _sort = SpendSort.newest;
                _uncleared = false;
              }),
              child: const Text('Reset'),
            ),
          ],
        ),
        Text('When', style: context.text.titleSmall),
        ChoiceChips<SpendPeriod>(
          values: SpendPeriod.values,
          selected: _period,
          labelOf: (p) => p.label,
          onSelected: (p) => setState(() => _period = p),
        ),
        DropdownButtonFormField<String?>(
          key: ValueKey(_envelopeId),
          initialValue: _envelopeId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Envelope'),
          items: [
            const DropdownMenuItem(child: Text('All envelopes')),
            for (final e in context.watchAll<Envelope>())
              DropdownMenuItem(value: e.id, child: Text(e.name)),
          ],
          onChanged: (v) => setState(() => _envelopeId = v),
        ),
        Text('Sort', style: context.text.titleSmall),
        ChoiceChips<SpendSort>(
          values: SpendSort.values,
          selected: _sort,
          labelOf: (s) => s.label,
          onSelected: (s) => setState(() => _sort = s),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: _uncleared,
          onChanged: (v) => setState(() => _uncleared = v),
          title: const Text('Pending only'),
          subtitle: const Text('Not yet matched to your bank statement'),
        ),
        FilledButton(
          onPressed: () => context.pop(_result),
          child: Text(count == 1 ? 'Show 1 expense' : 'Show $count expenses'),
        ),
      ],
    );
  }
}
