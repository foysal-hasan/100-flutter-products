import 'package:coinwise/core/core.dart';

import '../../domain/entry.dart';
import '../books_context.dart';
import '../widgets/category_picker.dart';
import '../widgets/form_fields.dart';

/// Creates an entry, edits [entry], or starts a new one from [copyOf].
class EntryFormPage extends StatefulWidget {
  const EntryFormPage({super.key, this.entry, this.copyOf, this.walletId});

  final Entry? entry;
  final Entry? copyOf;

  /// Preselected account.
  final String? walletId;

  @override
  State<EntryFormPage> createState() => _EntryFormPageState();
}

class _EntryFormPageState extends State<EntryFormPage> {
  final _form = GlobalKey<FormState>();
  late final Entry? _source = widget.entry ?? widget.copyOf;
  late final _title = TextEditingController(text: _source?.title);
  late final _amount = TextEditingController(
    text: AmountField.textOf(_source?.amount),
  );
  late final _note = TextEditingController(text: widget.entry?.note);
  late final _receipt = TextEditingController(text: widget.entry?.receipt);
  late bool _isIncome = _source?.isIncome ?? false;
  late String? _category = _source?.categoryId;
  late String? _wallet = _source?.walletId ?? widget.walletId;
  late DateTime _date = widget.entry?.date ?? DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_title, _amount, _note, _receipt]) {
      c.dispose();
    }
    super.dispose();
  }

  /// A known merchant fills in the category used last time.
  void _onMerchant(String merchant) {
    final last = context
        .readBooks()
        .ledger
        .where((e) => e.title == merchant && e.isIncome == _isIncome)
        .latest
        .firstOrNull;
    setState(() => _category = last?.categoryId ?? _category);
  }

  Future<void> _save(String walletId, String categoryId) async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final cubit = context.read<CollectionCubit<Entry>>();
    final entry = Entry(
      id: widget.entry?.id ?? newId(),
      title: _title.text.trim(),
      amount: AmountField.parse(_amount.text),
      categoryId: categoryId,
      walletId: walletId,
      date: _date,
      isIncome: _isIncome,
      note: _note.text.trim(),
      receipt: _receipt.text.trim(),
      ruleId: widget.entry?.ruleId,
    );
    final saved = await (widget.entry == null
        ? cubit.add(entry)
        : cubit.update(entry));
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) context.pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final categories = books.activeCategories(income: _isIncome);
    final categoryId = _category ?? books.favouriteCategory(income: _isIncome);
    final wallets = books.activeWallets;
    final walletId = _wallet ?? wallets.firstOrNull?.id;
    final merchants = <String>{
      for (final e in books.ledger.latest)
        if (e.isIncome == _isIncome) e.title,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry == null ? 'New entry' : 'Edit entry'),
      ),
      body: walletId == null || categoryId == null
          ? const EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Set up an account and a category first',
              message: 'You find both under Accounts and Settings.',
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
                  MerchantField(
                    controller: _title,
                    suggestions: merchants,
                    label: _isIncome ? 'Received from' : 'Paid to',
                    onPicked: _onMerchant,
                  ),
                  const SizedBox(height: Gap.lg),
                  CategoryPicker(
                    categories: categories,
                    selectedId: categoryId,
                    onSelected: (id) => setState(() => _category = id),
                  ),
                  const SizedBox(height: Gap.lg),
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
                  const SizedBox(height: Gap.sm),
                  PickerRow(
                    icon: Icons.event_outlined,
                    label: 'Date',
                    value: _date.isSameDay(DateTime.now())
                        ? 'Today'
                        : Fmt.date(_date),
                    onTap: () async {
                      final day = await pickDay(context, _date);
                      if (day != null && mounted) setState(() => _date = day);
                    },
                  ),
                  const SizedBox(height: Gap.lg),
                  TextFormField(
                    controller: _note,
                    maxLines: 3,
                    minLines: 1,
                    maxLength: 200,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                    ),
                  ),
                  TextFormField(
                    controller: _receipt,
                    maxLength: 40,
                    decoration: const InputDecoration(
                      labelText: 'Receipt or invoice number (optional)',
                    ),
                  ),
                  const SizedBox(height: Gap.sm),
                  FilledButton(
                    onPressed: _saving
                        ? null
                        : () => _save(walletId, categoryId),
                    child: const Text('Save entry'),
                  ),
                ],
              ),
            ),
    );
  }
}
