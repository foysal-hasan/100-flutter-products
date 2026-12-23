import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/money.dart';
import '../../domain/people.dart';
import '../../domain/split.dart';
import '../book_context.dart';
import '../widgets/category_choice.dart';
import '../widgets/common.dart';
import '../widgets/payers_sheet.dart';
import 'split_page.dart';

/// Adds an expense to a group, or edits [expense].
class ExpenseFormPage extends StatefulWidget {
  const ExpenseFormPage({super.key, required this.groupId, this.expense});

  final String groupId;
  final Expense? expense;

  @override
  State<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends State<ExpenseFormPage> {
  late final _title = TextEditingController(text: widget.expense?.title);
  late final _amount = TextEditingController(
    text: widget.expense == null ? '' : centsText(widget.expense!.total),
  );
  late final _note = TextEditingController(text: widget.expense?.note);
  late ExpenseCategory _category =
      widget.expense?.category ?? ExpenseCategory.food;
  late DateTime _date = widget.expense?.date ?? DateTime.now();
  late Map<String, int> _paidBy = widget.expense?.paidBy ?? const {me: 0};
  late SplitDraft _split = widget.expense?.split ?? const SplitDraft();
  RepeatFrequency? _repeat;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  int get _total => parseCents(_amount.text) ?? 0;

  /// A single payer always covers the whole amount.
  Map<String, int> get _payers =>
      _paidBy.length == 1 ? {_paidBy.keys.single: _total} : _paidBy;

  String? _problem(Group group) {
    final format = group.currency.format;
    if (_total <= 0) return 'Enter an amount up to 1,000,000';
    if (_title.text.trim().isEmpty) return 'What was it for?';
    final paid = _payers.values.fold<int>(0, (s, v) => s + v);
    if (paid != _total) {
      return 'The payers cover ${format(paid)} of ${format(_total)}';
    }
    return _split.problem(_total, format);
  }

  Future<void> _editSplit(Group group) async {
    if (_total <= 0) {
      setState(() => _error = 'Enter the amount first');
      return;
    }
    FocusScope.of(context).unfocus();
    final draft = await context.push<SplitDraft>(
      SplitPage(group: group, total: _total, initial: _split),
    );
    if (draft != null && mounted) {
      setState(() {
        _split = draft;
        _error = null;
      });
    }
  }

  Future<void> _editPayers(Group group) async {
    final payers = await context.sheet<Map<String, int>>(
      (_) => PayersSheet(group: group, total: _total, initial: _payers),
    );
    if (payers != null && mounted) setState(() => _paidBy = payers);
  }

  Future<void> _save(Group group) async {
    final problem = _problem(group);
    setState(() => _error = problem);
    if (problem != null || _busy) return;
    setState(() => _busy = true);
    final cubit = context.read<CollectionCubit<Expense>>();
    final repeating = context.read<CollectionCubit<RepeatingExpense>>();
    final old = widget.expense;
    var expense = Expense(
      id: old?.id ?? newId(),
      groupId: group.id,
      title: _title.text.trim(),
      category: _category,
      paidBy: _payers,
      shares: _split.sharesOf(_total, group.members),
      date: _date,
      createdBy: old?.createdBy ?? me,
      split: _split,
      note: _note.text.trim(),
      repeatId: old?.repeatId,
    );
    if (_repeat case final frequency?) {
      final repeat = RepeatingExpense(
        id: newId(),
        template: expense,
        frequency: frequency,
        day: _date.day,
        nextDate: _date.dateOnly,
      );
      expense = expense.copyWith(repeatId: repeat.id);
      await repeating.add(repeat.advanced());
    }
    final saved = await (old == null
        ? cubit.add(expense)
        : cubit.update(expense));
    if (!mounted) return;
    setState(() => _busy = false);
    if (saved) context.pop<void>();
  }

  Future<void> _pickDate() async {
    final day = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
    );
    if (day == null || !mounted) return;
    setState(
      () => _date = DateTime(
        day.year,
        day.month,
        day.day,
        _date.hour,
        _date.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final group = book.group(widget.groupId);
    if (group == null) return const Scaffold();
    final payers = _paidBy.keys.map(book.nameOf).join(', ');
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null ? 'Add expense' : 'Edit expense'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          TextField(
            key: const ValueKey('amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.text.headlineMedium,
            onChanged: (_) => setState(() => _error = null),
            decoration: InputDecoration(
              labelText: 'Amount',
              prefixText: '${group.currency.symbol.trim()} ',
            ),
          ),
          const SizedBox(height: Gap.md),
          TextField(
            key: const ValueKey('title'),
            controller: _title,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'What was it for?'),
          ),
          const SizedBox(height: Gap.lg),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 14,
              children: [
                for (final c in ExpenseCategory.values)
                  CategoryChoice(
                    c,
                    isSelected: c == _category,
                    onTap: () => setState(() => _category = c),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          PickerRow(
            label: 'Paid by',
            value: payers,
            leading: const Icon(Icons.payments_outlined, size: 20),
            onTap: () => _editPayers(group),
          ),
          const SizedBox(height: Gap.sm),
          PickerRow(
            label: 'Split',
            value: _splitLabel(group),
            leading: const Icon(Icons.call_split_rounded, size: 20),
            onTap: () => _editSplit(group),
          ),
          const SizedBox(height: Gap.sm),
          PickerRow(
            label: 'Date',
            value: _date.isSameDay(DateTime.now()) ? 'Today' : Fmt.date(_date),
            leading: const Icon(Icons.event_outlined, size: 20),
            onTap: _pickDate,
          ),
          if (widget.expense == null) ...[
            const SizedBox(height: Gap.sm),
            PickerRow(
              label: 'Repeats',
              value: _repeat?.label ?? 'Never',
              leading: const Icon(Icons.event_repeat_outlined, size: 20),
              onTap: () async {
                final index = await pickOption<int>(
                  context,
                  title: 'Repeats',
                  values: [0, 1, 2],
                  selected: _repeat == null ? 0 : _repeat!.index + 1,
                  labelOf: (i) =>
                      i == 0 ? 'Never' : RepeatFrequency.values[i - 1].label,
                );
                if (index == null || !mounted) return;
                setState(
                  () => _repeat = index == 0
                      ? null
                      : RepeatFrequency.values[index - 1],
                );
              },
            ),
          ],
          const SizedBox(height: Gap.lg),
          TextField(
            controller: _note,
            maxLength: 120,
            decoration: const InputDecoration(labelText: 'Note (optional)'),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: Text(
                _error!,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          FilledButton(
            onPressed: _busy ? null : () => _save(group),
            child: const Text('Save expense'),
          ),
        ],
      ),
    );
  }

  String _splitLabel(Group group) {
    final count = _split.sharesOf(_total, group.members).length;
    return _split.mode == SplitMode.equal
        ? count == group.members.length
              ? 'Equally, everyone'
              : 'Equally, $count people'
        : _split.mode.label;
  }
}
