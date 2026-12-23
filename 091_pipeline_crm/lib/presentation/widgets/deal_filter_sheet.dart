import 'package:pipeline_crm/core/core.dart';

import '../../domain/deal.dart';
import '../../domain/deal_filter.dart';
import '../../domain/team.dart';
import 'lookups.dart';

/// Pops with the chosen filter.
class DealFilterSheet extends StatefulWidget {
  const DealFilterSheet(this.initial, {super.key});

  final DealFilter initial;

  @override
  State<DealFilterSheet> createState() => _DealFilterSheetState();
}

class _DealFilterSheetState extends State<DealFilterSheet> {
  late var _owner = widget.initial.ownerId;
  late var _source = widget.initial.source;
  late var _min = widget.initial.minValue;
  late var _risk = widget.initial.atRiskOnly;
  late var _sort = widget.initial.sort;

  @override
  Widget build(BuildContext context) {
    final members = context.watch<CollectionCubit<Member>>().items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Filter and sort', style: context.text.titleLarge),
            ),
            TextButton(
              onPressed: () =>
                  context.pop(DealFilter(query: widget.initial.query)),
              child: const Text('Clear filters'),
            ),
          ],
        ),
        _Group(
          'Sort by',
          ChoiceChips<DealSort>(
            values: DealSort.values,
            selected: _sort,
            labelOf: (s) => s.label,
            onSelected: (s) => setState(() => _sort = s),
          ),
        ),
        _Group(
          'Owner',
          ChoiceChips<String?>(
            values: [null, for (final m in members) m.id],
            selected: _owner,
            labelOf: (id) => id == null ? 'Anyone' : context.memberName(id),
            onSelected: (id) => setState(() => _owner = id),
          ),
        ),
        _Group(
          'Source',
          ChoiceChips<LeadSource?>(
            values: const [null, ...LeadSource.values],
            selected: _source,
            labelOf: (s) => s?.label ?? 'Any',
            onSelected: (s) => setState(() => _source = s),
          ),
        ),
        _Group(
          'Value',
          ChoiceChips<double>(
            values: const [0, 10000, 25000, 50000],
            selected: _min,
            labelOf: (v) => v == 0 ? 'Any' : 'From ${Fmt.compact(v)}',
            onSelected: (v) => setState(() => _min = v),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Only deals that need attention'),
          value: _risk,
          onChanged: (v) => setState(() => _risk = v),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: () => context.pop(
            DealFilter(
              query: widget.initial.query,
              ownerId: _owner,
              source: _source,
              minValue: _min,
              atRiskOnly: _risk,
              sort: _sort,
            ),
          ),
          child: const Text('Show deals'),
        ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.title, this.child);

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Text(
          title,
          style: context.text.labelLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        child,
      ],
    ),
  );
}
