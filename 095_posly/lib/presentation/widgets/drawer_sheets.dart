import 'package:posly/core/core.dart';

import '../../domain/shift.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/shop_desk.dart';
import 'blocks.dart';
import 'form_fields.dart';
import 'keypad.dart';

/// Starts a shift with the counted float.
class OpenDrawerSheet extends StatefulWidget {
  const OpenDrawerSheet({super.key});

  @override
  State<OpenDrawerSheet> createState() => _OpenDrawerSheetState();
}

class _OpenDrawerSheetState extends State<OpenDrawerSheet> {
  var _cents = 15000;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Open the cash drawer', style: context.text.titleLarge),
      const SizedBox(height: 4),
      const Muted('Count the cash that is in it now.'),
      const SizedBox(height: 14),
      Text(
        context.money(_cents),
        textAlign: TextAlign.center,
        style: context.text.displaySmall,
      ),
      const SizedBox(height: 14),
      Keypad(cents: _cents, onChanged: (c) => setState(() => _cents = c)),
      const SizedBox(height: 14),
      FilledButton(
        onPressed: () {
          ShopDesk.of(context).openShift(_cents);
          context.pop<void>();
        },
        child: const Text('Open drawer'),
      ),
    ],
  );
}

/// Records cash put in or taken out.
class CashMovementSheet extends StatefulWidget {
  const CashMovementSheet(this.shift, {super.key, required this.expectedCents});

  final Shift shift;

  /// Cash in the drawer; no more than this can be taken out.
  final int expectedCents;

  @override
  State<CashMovementSheet> createState() => _CashMovementSheetState();
}

class _CashMovementSheetState extends State<CashMovementSheet> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  var _isOut = true;
  var _cents = 0;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    ShopDesk.of(
      context,
    ).moveCash(widget.shift, _isOut ? -_cents : _cents, _reason.text.trim());
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final tooMuch = _isOut && _cents > widget.expectedCents;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: true, label: Text('Take out')),
              ButtonSegment(value: false, label: Text('Put in')),
            ],
            selected: {_isOut},
            onSelectionChanged: (s) => setState(() => _isOut = s.first),
          ),
          Text(
            context.money(_cents),
            textAlign: TextAlign.center,
            style: context.text.displaySmall?.copyWith(
              color: tooMuch ? context.colors.error : null,
            ),
          ),
          TextFormField(
            controller: _reason,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Reason',
              hintText: 'Milk delivery',
            ),
            validator: Validators.required,
          ),
          Keypad(cents: _cents, onChanged: (c) => setState(() => _cents = c)),
          FilledButton(
            onPressed: _cents == 0 || tooMuch ? null : _save,
            child: Text(
              tooMuch
                  ? 'Only ${context.money(widget.expectedCents)} in the drawer'
                  : 'Save',
            ),
          ),
        ],
      ),
    );
  }
}

/// Counts coins and notes, or takes a typed total.
class CountCashPage extends StatefulWidget {
  const CountCashPage({super.key, required this.shift});

  final Shift shift;

  @override
  State<CountCashPage> createState() => _CountCashPageState();
}

class _CountCashPageState extends State<CountCashPage> {
  static const _values = [10000, 5000, 2000, 1000, 500, 100, 25, 10, 5, 1];

  final _form = GlobalKey<FormState>();
  final _note = TextEditingController();
  final _counts = {for (final v in _values) v: 0};

  int get _total => _counts.entries.fold(0, (sum, e) => sum + e.key * e.value);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _close() async {
    final desk = ShopDesk.of(context);
    final navigator = Navigator.of(context);
    final confirmed = await context.confirm(
      title: 'Close with ${desk.format(_total)}?',
      message: 'The count cannot be changed afterwards.',
      action: 'Close drawer',
    );
    if (!confirmed) return;
    await desk.closeShift(widget.shift, _total, _note.text);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: 'Count the drawer',
    formKey: _form,
    submitLabel: 'Close with ${context.money(_total)}',
    onSubmit: _total == 0 ? null : _close,
    children: [
      const Muted(
        'Count without looking at the expected amount. The difference is shown when you are done.',
      ),
      RowGroup(
        children: [
          for (final value in _values)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 4, 8, 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 82,
                    child: Text(
                      context.money(value),
                      style: context.text.titleSmall,
                    ),
                  ),
                  Expanded(
                    child: Muted(
                      _counts[value] == 0
                          ? ''
                          : context.money(value * _counts[value]!),
                    ),
                  ),
                  SizedBox(
                    width: 84,
                    child: TextFormField(
                      key: ValueKey('count_$value'),
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        hintText: '0',
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                      onChanged: (text) => setState(
                        () => _counts[value] = (int.tryParse(text) ?? 0).clamp(
                          0,
                          9999,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      TextFormField(
        controller: _note,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Note (optional)'),
      ),
    ],
  );
}
