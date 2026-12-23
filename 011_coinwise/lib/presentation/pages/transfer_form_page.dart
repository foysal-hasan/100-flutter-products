import 'package:coinwise/core/core.dart';

import '../../domain/wallet.dart';
import '../books_context.dart';
import '../widgets/form_fields.dart';

/// Moves money between two of the user's accounts.
class TransferFormPage extends StatefulWidget {
  const TransferFormPage({super.key, this.fromId, this.toId});

  final String? fromId;
  final String? toId;

  @override
  State<TransferFormPage> createState() => _TransferFormPageState();
}

class _TransferFormPageState extends State<TransferFormPage> {
  final _form = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late String? _from = widget.fromId;
  late String? _to = widget.toId;
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save(String from, String to) async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Transfer>>();
    final transfer = Transfer(
      id: newId(),
      fromId: from,
      toId: to,
      amount: AmountField.parse(_amount.text),
      date: _date,
      note: _note.text.trim(),
    );
    if (!await cubit.add(transfer) || !mounted) return;
    context
      ..undoable('Transfer recorded', () => cubit.remove(transfer.id))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final prefs = context.watchPreferences();
    final wallets = books.activeWallets;
    final from =
        _from ?? wallets.where((w) => w.id != _to).firstOrNull?.id ?? '';
    final to = _to ?? wallets.where((w) => w.id != from).firstOrNull?.id ?? '';
    final isValid = from.isNotEmpty && to.isNotEmpty && from != to;
    final source = books.wallet(from);
    final target = books.wallet(to);
    final owed = target != null && target.isCredit
        ? -books.balance(target)
        : 0.0;
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            AmountField(controller: _amount),
            if (owed > 0)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _amount.text = AmountField.textOf(owed),
                  child: Text('Pay full balance ${prefs.money(owed)}'),
                ),
              ),
            const SizedBox(height: Gap.lg),
            PickerRow(
              icon: Icons.north_east_rounded,
              label: 'From',
              value: source == null
                  ? 'Choose'
                  : '${source.name} · ${prefs.money(books.balance(source))}',
              onTap: () async {
                final id = await pickWallet(context, books, selectedId: from);
                if (id == null || !mounted) return;
                setState(() {
                  _to = id == to ? from : to;
                  _from = id;
                });
              },
            ),
            Center(
              child: IconButton(
                tooltip: 'Swap accounts',
                onPressed: () => setState(() {
                  _from = to;
                  _to = from;
                }),
                icon: const Icon(Icons.swap_vert_rounded),
              ),
            ),
            PickerRow(
              icon: Icons.south_west_rounded,
              label: 'To',
              value: target == null
                  ? 'Choose'
                  : '${target.name} · ${prefs.money(books.balance(target))}',
              onTap: () async {
                final id = await pickWallet(context, books, selectedId: to);
                if (id == null || !mounted) return;
                setState(() {
                  _from = id == from ? to : from;
                  _to = id;
                });
              },
            ),
            const SizedBox(height: Gap.lg),
            PickerRow(
              icon: Icons.event_outlined,
              label: 'Date',
              value: Fmt.date(_date),
              onTap: () async {
                final day = await pickDay(context, _date);
                if (day != null && mounted) setState(() => _date = day);
              },
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _note,
              maxLength: 60,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            Text(
              'Transfers never count as income or spending.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.lg),
            FilledButton(
              onPressed: isValid ? () => _save(from, to) : null,
              child: const Text('Record transfer'),
            ),
          ],
        ),
      ),
    );
  }
}
