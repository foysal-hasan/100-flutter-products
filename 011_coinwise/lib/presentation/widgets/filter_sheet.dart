import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/entry_filter.dart';
import '../books_context.dart';

/// Edits the less common criteria of an [EntryFilter]. Pops the new filter.
class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key, required this.initial, required this.books});

  final EntryFilter initial;
  final Books books;

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  final _form = GlobalKey<FormState>();
  late final _min = TextEditingController(
    text: _text(widget.initial.minAmount),
  );
  late final _max = TextEditingController(
    text: _text(widget.initial.maxAmount),
  );
  late final Set<String> _categories = {...widget.initial.categoryIds};
  late String? _wallet = widget.initial.walletId;
  late EntrySort _sort = widget.initial.sort;
  late bool _allTime = widget.initial.allTime;

  static String _text(double? value) =>
      value == null ? '' : value.toStringAsFixed(value % 1 == 0 ? 0 : 2);

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  double? _amount(TextEditingController c) => double.tryParse(c.text.trim());

  String? _validate(String? value) {
    if ((value ?? '').trim().isEmpty) return null;
    final error = Validators.number(min: 0)(value);
    if (error != null) return error;
    final min = _amount(_min);
    final max = _amount(_max);
    return min != null && max != null && min > max ? 'Min is above max' : null;
  }

  void _apply() {
    if (!_form.currentState!.validate()) return;
    context.pop(
      EntryFilter(
        query: widget.initial.query,
        income: widget.initial.income,
        categoryIds: _categories,
        walletId: _wallet,
        minAmount: _amount(_min),
        maxAmount: _amount(_max),
        sort: _sort,
        allTime: _allTime,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final symbol = context.watchPreferences().currency.symbol;
    const header = EdgeInsets.only(top: 18, bottom: 8);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Filter and sort', style: context.text.titleLarge),
              ),
              TextButton(
                onPressed: () => context.pop(
                  EntryFilter(
                    query: widget.initial.query,
                    income: widget.initial.income,
                  ),
                ),
                child: const Text('Reset'),
              ),
            ],
          ),
          const SectionHeader('Sort by', padding: header),
          ChoiceChips<EntrySort>(
            values: EntrySort.values,
            labelOf: (s) => s.label,
            selected: _sort,
            onSelected: (s) => setState(() => _sort = s),
          ),
          const SectionHeader('Categories', padding: header),
          Wrap(
            spacing: Gap.sm,
            children: [
              for (final c in widget.books.categories)
                FilterChip(
                  label: Text(
                    c.name,
                    style: TextStyle(
                      color: _categories.contains(c.id)
                          ? context.colors.onPrimary
                          : context.colors.onSurface,
                    ),
                  ),
                  selected: _categories.contains(c.id),
                  onSelected: (on) => setState(
                    () => on ? _categories.add(c.id) : _categories.remove(c.id),
                  ),
                ),
            ],
          ),
          const SectionHeader('Account', padding: header),
          ChoiceChips<String?>(
            values: [null, for (final w in widget.books.wallets) w.id],
            labelOf: (id) => id == null ? 'Any' : widget.books.walletName(id),
            selected: _wallet,
            onSelected: (id) => setState(() => _wallet = id),
          ),
          const SectionHeader('Amount', padding: header),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.md,
            children: [
              for (final (label, controller) in [('Min', _min), ('Max', _max)])
                Expanded(
                  child: TextFormField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    validator: _validate,
                    decoration: InputDecoration(
                      labelText: label,
                      prefixText: '$symbol ',
                    ),
                  ),
                ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Search all months'),
            value: _allTime,
            onChanged: (value) => setState(() => _allTime = value),
          ),
          const SizedBox(height: Gap.sm),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _apply,
              child: const Text('Show entries'),
            ),
          ),
        ],
      ),
    );
  }
}
