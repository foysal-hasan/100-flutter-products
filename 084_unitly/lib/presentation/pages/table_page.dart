import 'package:flutter/services.dart';
import 'package:unitly/core/core.dart';

import '../../domain/units.dart';
import '../cubits/settings_cubit.dart';

/// Printable list of values at a regular step.
class TablePage extends StatefulWidget {
  const TablePage({
    super.key,
    required this.category,
    required this.from,
    required this.to,
  });

  final UnitCategory category;
  final Unit from;
  final Unit to;

  @override
  State<TablePage> createState() => _TablePageState();
}

class _TablePageState extends State<TablePage> {
  static const _rows = 20;

  late final _start = TextEditingController(
    text: widget.category == UnitCategory.temperature ? '-20' : '5',
  );
  double _step = 5;

  @override
  void dispose() {
    _start.dispose();
    super.dispose();
  }

  List<double> get _values {
    final start = double.tryParse(_start.text) ?? 0;
    return [for (var i = 0; i < _rows; i++) start + i * _step];
  }

  Future<void> _copy() async {
    final lines = [
      '${widget.from.symbol},${widget.to.symbol}',
      for (final v in _values)
        '${formatValue(v)},${formatValue(convert(v, widget.from, widget.to))}',
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (mounted) context.toast('Table copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>().state;
    final muted = context.text.titleSmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.from.symbol} to ${widget.to.symbol}'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: _copy,
            icon: const Icon(Icons.copy_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Row(
            spacing: 14,
            children: [
              SizedBox(
                width: 116,
                child: TextField(
                  controller: _start,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(labelText: 'Start at'),
                ),
              ),
              Expanded(
                child: ChoiceChips<double>(
                  values: const [0.5, 1, 5, 10, 100],
                  selected: _step,
                  labelOf: (s) => '+${formatValue(s)}',
                  onSelected: (s) => setState(() => _step = s),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                _TableRow(
                  left: Text(widget.from.name, style: muted),
                  right: Text(widget.to.name, style: muted),
                ),
                for (final (i, v) in _values.indexed)
                  _TableRow(
                    isShaded: i.isEven,
                    left: Text(
                      settings.format(v),
                      style: context.text.titleMedium,
                    ),
                    right: Text(
                      settings.format(convert(v, widget.from, widget.to)),
                      style: context.text.titleMedium?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({
    required this.left,
    required this.right,
    this.isShaded = false,
  });

  final Widget left;
  final Widget right;
  final bool isShaded;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: isShaded
        ? context.colors.primary.withValues(alpha: 0.06)
        : Colors.transparent,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      child: Row(
        children: [
          Expanded(child: left),
          Expanded(child: right),
        ],
      ),
    ),
  );
}
