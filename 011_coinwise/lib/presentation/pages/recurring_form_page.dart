import 'package:coinwise/core/core.dart';

import '../../domain/entry.dart';
import '../../domain/recurring.dart';
import '../books_context.dart';
import '../widgets/category_picker.dart';
import '../widgets/form_fields.dart';

/// Creates a recurring rule, optionally from an entry, or edits [rule].
class RecurringFormPage extends StatefulWidget {
  const RecurringFormPage({super.key, this.rule, this.fromEntry});

  final RecurringRule? rule;
  final Entry? fromEntry;

  @override
  State<RecurringFormPage> createState() => _RecurringFormPageState();
}

class _RecurringFormPageState extends State<RecurringFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(
    text: widget.rule?.title ?? widget.fromEntry?.title,
  );
  late final _amount = TextEditingController(
    text: AmountField.textOf(widget.rule?.amount ?? widget.fromEntry?.amount),
  );
  late bool _isIncome =
      widget.rule?.isIncome ?? widget.fromEntry?.isIncome ?? false;
  late String? _category =
      widget.rule?.categoryId ?? widget.fromEntry?.categoryId;
  late String? _wallet = widget.rule?.walletId ?? widget.fromEntry?.walletId;
  late Frequency _frequency = widget.rule?.frequency ?? Frequency.monthly;
  late DateTime _due = widget.rule?.nextDue ?? _firstDue();
  late bool _auto = widget.rule?.autoPost ?? false;

  DateTime _firstDue() {
    final today = DateTime.now().dateOnly;
    final from = widget.fromEntry?.date.dateOnly;
    return from == null
        ? today
        : DateTime(from.year, from.month + 1, from.day).isBefore(today)
        ? today
        : DateTime(from.year, from.month + 1, from.day);
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(String categoryId, String walletId) async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<RecurringRule>>();
    final old = widget.rule;
    final keepsSchedule =
        old != null && old.frequency == _frequency && old.nextDue == _due;
    final rule = RecurringRule(
      id: old?.id ?? newId(),
      title: _title.text.trim(),
      amount: AmountField.parse(_amount.text),
      categoryId: categoryId,
      walletId: walletId,
      frequency: _frequency,
      anchor: keepsSchedule ? old.anchor : _due,
      nextDue: _due,
      isIncome: _isIncome,
      autoPost: _auto,
      isPaused: old?.isPaused ?? false,
    );
    final saved = await (old == null ? cubit.add(rule) : cubit.update(rule));
    if (saved && mounted) context.pop<void>();
  }

  Future<void> _togglePause() async {
    final cubit = context.read<CollectionCubit<RecurringRule>>();
    final rule = widget.rule!;
    final next = rule.isPaused
        ? rule.resumed(DateTime.now())
        : rule.copyWith(isPaused: true);
    if (!await cubit.update(next) || !mounted) return;
    context
      ..toast(rule.isPaused ? '${rule.title} resumed' : '${rule.title} paused')
      ..pop<void>();
  }

  Future<void> _delete() async {
    final cubit = context.read<CollectionCubit<RecurringRule>>();
    final rule = widget.rule!;
    if (!await cubit.remove(rule.id) || !mounted) return;
    context
      ..undoable(
        '${rule.title} deleted. Past entries stay.',
        () => cubit.add(rule),
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final prefs = context.watchPreferences();
    final rule = widget.rule;
    final categories = books.activeCategories(income: _isIncome);
    final categoryId = _category ?? categories.firstOrNull?.id;
    final walletId = _wallet ?? books.activeWallets.firstOrNull?.id;
    return Scaffold(
      appBar: AppBar(
        title: Text(rule == null ? 'New recurring entry' : 'Edit recurring'),
        actions: [
          if (rule != null) ...[
            IconButton(
              tooltip: rule.isPaused ? 'Resume' : 'Pause',
              onPressed: _togglePause,
              icon: Icon(
                rule.isPaused
                    ? Icons.play_circle_outline_rounded
                    : Icons.pause_circle_outline_rounded,
              ),
            ),
            IconButton(
              tooltip: 'Delete recurring entry',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: categoryId == null || walletId == null
          ? const EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Set up an account and a category first',
            )
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: false, label: Text('Expense')),
                      ButtonSegment(value: true, label: Text('Income')),
                    ],
                    selected: {_isIncome},
                    onSelectionChanged: (value) => setState(() {
                      _isIncome = value.first;
                      _category = null;
                    }),
                  ),
                  const SizedBox(height: Gap.lg),
                  AmountField(controller: _amount),
                  const SizedBox(height: Gap.md),
                  TextFormField(
                    key: const ValueKey('title'),
                    controller: _title,
                    maxLength: 60,
                    textCapitalization: TextCapitalization.words,
                    validator: Validators.required,
                    decoration: const InputDecoration(labelText: 'Name'),
                  ),
                  ChoiceChips<Frequency>(
                    values: Frequency.values,
                    labelOf: (f) => f.label,
                    selected: _frequency,
                    onSelected: (f) => setState(() => _frequency = f),
                  ),
                  const SizedBox(height: Gap.md),
                  PickerRow(
                    icon: Icons.event_outlined,
                    label: 'Next date',
                    value: Fmt.date(_due),
                    onTap: () async {
                      final day = await pickDay(
                        context,
                        _due,
                        last: DateTime.now().add(const Duration(days: 730)),
                      );
                      if (day != null && mounted) setState(() => _due = day);
                    },
                  ),
                  const SizedBox(height: Gap.sm),
                  PickerRow(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Account',
                    value: books.walletName(walletId),
                    onTap: () async {
                      final id = await pickWallet(
                        context,
                        books,
                        selectedId: walletId,
                      );
                      if (id != null && mounted) setState(() => _wallet = id);
                    },
                  ),
                  const SectionHeader('Category'),
                  CategoryPicker(
                    categories: categories,
                    selectedId: categoryId,
                    onSelected: (id) => setState(() => _category = id),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Record automatically'),
                    subtitle: const Text(
                      'Otherwise it waits for you to confirm it was paid.',
                    ),
                    value: _auto,
                    onChanged: (value) => setState(() => _auto = value),
                  ),
                  if (rule != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Gap.sm),
                      child: Text(
                        'Costs ${prefs.money(rule.yearlyAmount)} a year. '
                        'Recorded '
                        '${books.entries.where((e) => e.ruleId == rule.id).length} '
                        'times so far.',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  const SizedBox(height: Gap.md),
                  FilledButton(
                    onPressed: () => _save(categoryId, walletId),
                    child: const Text('Save recurring entry'),
                  ),
                ],
              ),
            ),
    );
  }
}
