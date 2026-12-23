import 'package:currencygo/core/core.dart';

import '../../domain/alert.dart';
import '../../domain/currency.dart';
import '../travel_context.dart';
import '../widgets/bits.dart';
import '../widgets/currency_badge.dart';
import 'currency_picker_page.dart';

/// Creates or edits a rate alert.
class AlertFormPage extends StatefulWidget {
  const AlertFormPage({super.key, this.existing, this.from, this.to});

  final RateAlert? existing;
  final String? from;
  final String? to;

  @override
  State<AlertFormPage> createState() => _AlertFormPageState();
}

class _AlertFormPageState extends State<AlertFormPage> {
  late String _from = widget.existing?.from ?? widget.from ?? context.home.id;
  late String _to = widget.existing?.to ?? widget.to ?? _firstOther();
  late bool _above = widget.existing?.above ?? true;
  late final _target = TextEditingController(
    text: widget.existing == null
        ? _suggest(0.02)
        : '${widget.existing!.target}',
  );

  String _firstOther() => context
      .read<CollectionCubit<Currency>>()
      .items
      .firstWhere((c) => c.id != _from)
      .id;

  double get _rate {
    final from = context.currency(_from);
    final to = context.currency(_to);
    return from == null || to == null ? 0 : from.convert(1, to);
  }

  /// Today's rate moved by [step] in the chosen direction.
  String _suggest(double step) {
    final value = _rate * (1 + (_above ? step : -step));
    return value.toStringAsFixed(value >= 100 ? 1 : 4);
  }

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  void _change(VoidCallback change) => setState(() {
    change();
    _target.text = _suggest(0.02);
  });

  Future<void> _save() async {
    final cubit = context.read<CollectionCubit<RateAlert>>();
    final alert = RateAlert(
      id: widget.existing?.id ?? newId(),
      from: _from,
      to: _to,
      above: _above,
      target: double.parse(_target.text),
      created: widget.existing?.created ?? DateTime.now(),
    );
    final saved = widget.existing == null
        ? await cubit.add(alert)
        : await cubit.update(alert);
    if (!saved || !mounted) return;
    context
      ..pop<void>()
      ..toast('Watching $_from to $_to');
  }

  @override
  Widget build(BuildContext context) {
    final alerts = context.watch<CollectionCubit<RateAlert>>().items;
    final problem = RateAlert.validate(
      from: _from,
      to: _to,
      target: double.tryParse(_target.text),
      above: _above,
      rate: _rate,
      existing: alerts,
      ignoreId: widget.existing?.id,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'New alert' : 'Edit alert'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: FilledButton(
            onPressed: problem == null ? _save : null,
            child: const Text('Save alert'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                _CurrencyRow(
                  label: 'When one',
                  code: _from,
                  onPicked: (v) => _change(() => _from = v),
                ),
                const Divider(indent: 58),
                _CurrencyRow(
                  label: 'is worth, in',
                  code: _to,
                  onPicked: (v) => _change(() => _to = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.xl),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: true, label: Text('At or above')),
              ButtonSegment(value: false, label: Text('At or below')),
            ],
            selected: {_above},
            onSelectionChanged: (v) => _change(() => _above = v.first),
          ),
          const SizedBox(height: Gap.lg),
          TextField(
            controller: _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.text.headlineSmall,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Target rate',
              suffixText: _to,
              helperText: 'Today: ${formatRate(_rate)}',
              errorText: problem,
            ),
          ),
          const SizedBox(height: Gap.md),
          Wrap(
            spacing: 8,
            children: [
              for (final step in [0.01, 0.02, 0.05])
                ActionChip(
                  label: Text('${_above ? '+' : '-'}${Fmt.percent(step)}'),
                  onPressed: () =>
                      setState(() => _target.text = _suggest(step)),
                ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          Text(
            'Alerts are checked against the rates in the app and show up as a '
            'badge on the Alerts tab.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow({
    required this.label,
    required this.code,
    required this.onPicked,
  });

  final String label;
  final String code;
  final ValueChanged<String> onPicked;

  @override
  Widget build(BuildContext context) {
    final currency = context.currency(code);
    if (currency == null) return const SizedBox.shrink();
    return RowTile(
      leading: CurrencyBadge(currency),
      title: currency.name,
      subtitle: label,
      trailing: const Icon(Icons.expand_more_rounded),
      onTap: () => pickCurrency(
        context,
        title: 'Choose a currency',
        selected: code,
        onPicked: onPicked,
      ),
    );
  }
}
