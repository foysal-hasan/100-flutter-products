import 'package:flutter/services.dart';
import 'package:unitly/core/core.dart';

import '../../domain/catalog.dart';
import '../../domain/records.dart';
import '../../domain/units.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/unit_field.dart';
import 'table_page.dart';
import '../widgets/every_unit.dart';

class ConverterPage extends StatefulWidget {
  const ConverterPage({
    super.key,
    required this.category,
    this.from,
    this.to,
    this.value = 1,
  });

  final UnitCategory category;
  final String? from;
  final String? to;
  final double value;

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  late final CollectionCubit<Conversion> _history = context.read();
  late final bool _savesAutomatically = context
      .read<SettingsCubit>()
      .state
      .savesAutomatically;
  late final List<Unit> _units = context.read<SettingsCubit>().state.ordered(
    Catalog(
      context.read<CollectionCubit<CustomUnit>>().items,
    ).unitsOf(widget.category),
  );
  late Unit _from = _unit(widget.from) ?? _units[0];
  late Unit _to =
      _unit(widget.to) ?? _units.firstWhere((u) => !identical(u, _from));
  late final _top = TextEditingController(text: formatValue(widget.value));
  late final _bottom = TextEditingController(
    text: formatValue(convert(widget.value, _from, _to)),
  );
  bool _isDirty = false;

  Unit? _unit(String? symbol) =>
      _units.where((u) => u.symbol == symbol).firstOrNull;

  @override
  void initState() {
    super.initState();
    // Touches the late fields that dispose needs without a context.
    _history;
    _savesAutomatically;
  }

  @override
  void dispose() {
    final value = _value;
    if (_savesAutomatically && _isDirty && value != null) _record(value);
    _top.dispose();
    _bottom.dispose();
    super.dispose();
  }

  double? get _value => double.tryParse(_top.text);

  void _fromTop() {
    final value = _value;
    _isDirty = true;
    setState(
      () => _bottom.text = value == null
          ? ''
          : formatValue(convert(value, _from, _to)),
    );
  }

  void _fromBottom() {
    final value = double.tryParse(_bottom.text);
    _isDirty = true;
    setState(
      () => _top.text = value == null
          ? ''
          : formatValue(convert(value, _to, _from)),
    );
  }

  void _swap() {
    final previousFrom = _from;
    _from = _to;
    _to = previousFrom;
    _fromTop();
  }

  void _toggleFavourite(Favourite? existing) {
    final cubit = context.read<CollectionCubit<Favourite>>();
    if (existing != null) {
      cubit.remove(existing.id);
    } else {
      cubit.add(
        Favourite(
          id: newId(),
          category: widget.category,
          from: _from.symbol,
          to: _to.symbol,
        ),
      );
    }
  }

  /// Adds the conversion unless it repeats the latest entry.
  bool _record(double value) {
    final entry = Conversion(
      id: newId(),
      category: widget.category,
      from: _from.symbol,
      to: _to.symbol,
      value: value,
      createdAt: DateTime.now(),
    );
    final latest = _history.items.firstOrNull;
    if (latest != null && latest.repeats(entry)) return false;
    _history.add(entry);
    return true;
  }

  void _save(double value) {
    _isDirty = false;
    context.toast(
      _record(value) ? 'Saved to history' : 'Already the latest entry',
    );
  }

  Future<void> _copy() async {
    final text = '${_bottom.text} ${_to.symbol}';
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) context.toast('Copied $text');
  }

  @override
  Widget build(BuildContext context) {
    final favourite = context
        .watch<CollectionCubit<Favourite>>()
        .items
        .where((f) => f.matches(widget.category, _from, _to))
        .firstOrNull;
    final value = _value;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.label),
        actions: [
          IconButton(
            tooltip: 'Conversion table',
            onPressed: () => context.push<void>(
              TablePage(category: widget.category, from: _from, to: _to),
            ),
            icon: const Icon(Icons.table_rows_outlined),
          ),
          IconButton(
            tooltip: favourite == null
                ? 'Add to favourites'
                : 'Remove from favourites',
            onPressed: () => _toggleFavourite(favourite),
            icon: Icon(
              favourite == null
                  ? Icons.star_outline_rounded
                  : Icons.star_rounded,
              color: favourite == null ? null : const Color(0xFFF5A524),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          UnitField(
            fieldKey: const ValueKey('from_field'),
            controller: _top,
            units: _units,
            unit: _from,
            onChanged: _fromTop,
            onUnitChanged: (u) {
              _from = u;
              _fromTop();
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Center(
              child: IconButton.filled(
                tooltip: 'Swap units',
                onPressed: _swap,
                icon: const Icon(Icons.swap_vert_rounded),
              ),
            ),
          ),
          UnitField(
            fieldKey: const ValueKey('to_field'),
            controller: _bottom,
            units: _units,
            unit: _to,
            onChanged: _fromBottom,
            onUnitChanged: (u) {
              _to = u;
              _fromTop();
            },
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: value == null ? null : _copy,
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy'),
                ),
              ),
              Expanded(
                child: FilledButton.icon(
                  onPressed: value == null ? null : () => _save(value),
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('Save'),
                ),
              ),
            ],
          ),
          if (value != null)
            EveryUnit(
              category: widget.category,
              units: _units,
              from: _from,
              value: value,
            ),
        ],
      ),
    );
  }
}
