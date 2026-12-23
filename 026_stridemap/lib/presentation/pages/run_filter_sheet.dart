import 'package:stridemap/core/core.dart';

import '../../domain/run.dart';
import '../../domain/run_query.dart';
import '../widgets/fields.dart';
import '../widgets/run_context.dart';

/// Returns the edited [RunQuery].
class RunFilterSheet extends StatefulWidget {
  const RunFilterSheet({super.key, required this.query});

  final RunQuery query;

  @override
  State<RunFilterSheet> createState() => _RunFilterSheetState();
}

class _RunFilterSheetState extends State<RunFilterSheet> {
  late RunType? _type = widget.query.type;
  late String? _shoeId = widget.query.shoeId;
  late double _minKm = widget.query.minKm;
  late RunSort _sort = widget.query.sort;

  @override
  Widget build(BuildContext context) {
    final unit = context.prefs.unit;
    final shoes = context.shoes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Filter and sort', style: context.text.headlineSmall),
        const FieldLabel('Sort by'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final sort in RunSort.values)
              ChoiceChip(
                label: Text(
                  sort.label,
                  style: TextStyle(
                    color: sort == _sort ? context.colors.onPrimary : null,
                  ),
                ),
                selected: sort == _sort,
                onSelected: (_) => setState(() => _sort = sort),
              ),
          ],
        ),
        const FieldLabel('Type'),
        ChoiceChips<RunType?>(
          values: const [null, ...RunType.values],
          selected: _type,
          labelOf: (type) => type?.label ?? 'Any',
          onSelected: (type) => setState(() => _type = type),
        ),
        const FieldLabel('Shoes'),
        ChoiceChips<String?>(
          values: [null, for (final s in shoes) s.id],
          selected: _shoeId,
          labelOf: (id) =>
              shoes.where((s) => s.id == id).firstOrNull?.name ?? 'Any',
          onSelected: (id) => setState(() => _shoeId = id),
        ),
        FieldLabel(
          _minKm == 0
              ? 'Any distance'
              : 'At least ${unit.distance(_minKm, decimals: 0)}',
        ),
        Slider(
          value: _minKm,
          max: 20,
          divisions: 20,
          label: unit.distance(_minKm, decimals: 0),
          onChanged: (value) => setState(() => _minKm = value),
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.pop(RunQuery(text: widget.query.text)),
                child: const Text('Reset'),
              ),
            ),
            Expanded(
              child: FilledButton(
                onPressed: () => context.pop(
                  RunQuery(
                    text: widget.query.text,
                    type: _type,
                    shoeId: _shoeId,
                    minKm: _minKm,
                    sort: _sort,
                  ),
                ),
                child: const Text('Show runs'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
