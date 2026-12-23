import 'package:propertypro/core/core.dart';

import '../../domain/property.dart';
import '../../domain/search.dart';
import '../market_scope.dart';

/// Edits search criteria. Pops the filter to apply.
class FilterPage extends StatefulWidget {
  const FilterPage({super.key, required this.initial});

  final HomeFilter initial;

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  late HomeFilter _filter = widget.initial;

  void _set(HomeFilter next) => setState(() => _filter = next);

  Future<void> _save() async {
    final name = await context.sheet<String>((_) => _NameForm(_filter.summary));
    if (name == null || !mounted) return;
    await context.read<CollectionCubit<SavedSearch>>().add(
      SavedSearch(
        id: newId(),
        name: name,
        filter: _filter,
        checkedAt: DateTime.now(),
      ),
    );
    if (mounted) context.toast('Search saved. New homes appear in Updates.');
  }

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final count = _filter.apply(market.homes).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filters'),
        actions: [
          TextButton(
            onPressed: () => _set(HomeFilter(query: _filter.query)),
            child: const Text('Reset'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            spacing: Gap.md,
            children: [
              OutlinedButton(
                onPressed: _save,
                child: const Text('Save search'),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: () => context.pop(_filter),
                  child: Text('Show $count ${count == 1 ? 'home' : 'homes'}'),
                ),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SectionHeader(
            'Price',
            padding: const EdgeInsets.only(bottom: 4),
            actionLabel: 'Use my budget',
            onAction: () => _set(
              _filter.copyWith(
                minPrice: HomeFilter.lowest,
                maxPrice: market.budget.clamp(
                  HomeFilter.lowest + 50000,
                  HomeFilter.highest,
                ),
              ),
            ),
          ),
          Text(
            '${shortPrice(_filter.minPrice)} to '
            '${_filter.maxPrice >= HomeFilter.highest ? 'any price' : shortPrice(_filter.maxPrice)}',
            style: context.text.titleMedium,
          ),
          RangeSlider(
            values: RangeValues(
              _filter.minPrice.toDouble(),
              _filter.maxPrice.toDouble(),
            ),
            min: HomeFilter.lowest.toDouble(),
            max: HomeFilter.highest.toDouble(),
            divisions: 72,
            onChanged: (v) => _set(
              _filter.copyWith(
                minPrice: v.start.round(),
                maxPrice: v.end.round(),
              ),
            ),
          ),
          const SectionHeader('Type'),
          _Chips<PropertyType>(
            values: PropertyType.values,
            selected: _filter.types,
            labelOf: (t) => t.label,
            onChanged: (v) => _set(_filter.copyWith(types: v)),
          ),
          const SectionHeader('Rooms and size'),
          Card(
            child: Column(
              children: [
                _Stepper(
                  'Bedrooms',
                  _filter.minBeds,
                  (v) => _set(_filter.copyWith(minBeds: v)),
                ),
                const Divider(indent: 16),
                _Stepper(
                  'Bathrooms',
                  _filter.minBaths,
                  (v) => _set(_filter.copyWith(minBaths: v)),
                ),
                const Divider(indent: 16),
                ListTile(
                  title: const Text('Size'),
                  trailing: DropdownButton<int>(
                    value: _filter.minSqft,
                    underline: const SizedBox(),
                    items: [
                      for (final s in const [0, 800, 1200, 1600, 2000, 3000])
                        DropdownMenuItem(
                          value: s,
                          child: Text(s == 0 ? 'Any' : '${market.size(s)}+'),
                        ),
                    ],
                    onChanged: (v) => _set(_filter.copyWith(minSqft: v)),
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Area'),
          _Chips<String>(
            values: areas,
            selected: _filter.areas,
            labelOf: (a) => a,
            onChanged: (v) => _set(_filter.copyWith(areas: v)),
          ),
          const SectionHeader('Must have'),
          _Chips<String>(
            values: features,
            selected: _filter.features,
            labelOf: (f) => f,
            onChanged: (v) => _set(_filter.copyWith(features: v)),
          ),
          const SizedBox(height: Gap.lg),
          Card(
            child: SwitchListTile(
              title: const Text('Reduced price only'),
              value: _filter.reducedOnly,
              onChanged: (v) => _set(_filter.copyWith(reducedOnly: v)),
            ),
          ),
          const SectionHeader('Sort by'),
          ChoiceChips<HomeSort>(
            values: HomeSort.values,
            selected: _filter.sort,
            labelOf: (s) => s.label,
            onSelected: (s) => _set(_filter.copyWith(sort: s)),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper(this.label, this.value, this.onChanged);

  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label),
    subtitle: Text(value == 0 ? 'Any' : '$value or more'),
    trailing: QuantityStepper(
      value: value,
      min: 0,
      max: 5,
      onChanged: onChanged,
    ),
  );
}

class _Chips<T> extends StatelessWidget {
  const _Chips({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final List<T> values;
  final Set<T> selected;
  final String Function(T value) labelOf;
  final ValueChanged<Set<T>> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Gap.sm,
    runSpacing: Gap.sm,
    children: [
      for (final v in values)
        FilterChip(
          label: Text(
            labelOf(v),
            style: TextStyle(
              color: selected.contains(v)
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
          selected: selected.contains(v),
          onSelected: (on) =>
              onChanged(on ? {...selected, v} : ({...selected}..remove(v))),
        ),
    ],
  );
}

class _NameForm extends StatefulWidget {
  const _NameForm(this.summary);

  final String summary;

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text('Save this search', style: context.text.titleLarge),
        Text(widget.summary),
        TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 30,
          validator: Validators.required,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) {
              context.pop(_name.text.trim());
            }
          },
          child: const Text('Save search'),
        ),
      ],
    ),
  );
}
