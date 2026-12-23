import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../cubits/crate_prefs.dart';
import '../widgets/vinyl.dart';

/// Lends [record], or lets the user pick one that is home.
class LoanFormPage extends StatefulWidget {
  const LoanFormPage({super.key, this.record});

  final VinylRecord? record;

  @override
  State<LoanFormPage> createState() => _LoanFormPageState();
}

class _LoanFormPageState extends State<LoanFormPage> {
  final _form = GlobalKey<FormState>();
  final _borrower = TextEditingController();
  final _note = TextEditingController();
  late String? _recordId = widget.record?.id;
  late DateTime _dueAt = _defaultDue();

  DateTime _defaultDue() {
    final today = DateTime.now();
    final days = context.read<CratePrefsCubit>().state.loanDays;
    return DateTime(today.year, today.month, today.day + days);
  }

  @override
  void dispose() {
    _borrower.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dueAt,
      firstDate: DateTime(now.year, now.month, now.day + 1),
      lastDate: DateTime(now.year + 2),
    );
    if (date != null && mounted) setState(() => _dueAt = date);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<CollectionCubit<Loan>>().add(
      Loan(
        id: newId(),
        recordId: _recordId!,
        borrower: _borrower.text.trim(),
        lentAt: DateTime.now(),
        dueAt: _dueAt,
        note: _note.text.trim(),
      ),
    );
    context
      ..pop<void>()
      ..toast('Lent until ${Fmt.weekday(_dueAt)}');
  }

  @override
  Widget build(BuildContext context) {
    final crate = context.watchCrate();
    final home = crate.records.where((r) => crate.isHome(r.id)).toList()
      ..sort((a, b) => a.title.compareTo(b.title));
    final record = crate.record(_recordId);
    final friends = {for (final l in crate.loans) l.borrower}.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: const Text('Lend a record')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            if (record != null) ...[
              Center(child: Sleeve(record: record, size: 150)),
              const SizedBox(height: 20),
            ],
            DropdownButtonFormField<String>(
              initialValue: _recordId,
              isExpanded: true,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Record'),
              items: [
                for (final r in home)
                  DropdownMenuItem(
                    value: r.id,
                    child: Text(
                      '${r.title}, ${r.artist}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (id) => setState(() => _recordId = id),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _borrower,
              textCapitalization: TextCapitalization.words,
              validator: Validators.required,
              decoration: const InputDecoration(labelText: 'Who is borrowing?'),
            ),
            if (friends.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final name in friends)
                    ActionChip(
                      label: Text(name),
                      onPressed: () => _borrower.text = name,
                    ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event_rounded),
              label: Text('Back by ${Fmt.weekday(_dueAt)}'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            const SizedBox(height: 22),
            FilledButton(onPressed: _save, child: const Text('Lend it')),
          ],
        ),
      ),
    );
  }
}
