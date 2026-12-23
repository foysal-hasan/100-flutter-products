import 'package:fuelmate/core/core.dart';

import '../../domain/costs.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import '../widgets/form_fields.dart';

/// Logs an expense, or edits [expense] when given.
class ExpenseFormPage extends StatefulWidget {
  const ExpenseFormPage({super.key, required this.vehicleId, this.expense});

  final String vehicleId;
  final Expense? expense;

  @override
  State<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends State<ExpenseFormPage> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.expense == null
        ? ''
        : fieldNumber(widget.expense!.cents / 100),
  );
  late final _note = TextEditingController(text: widget.expense?.note);
  late CostCategory _category =
      widget.expense?.category ?? CostCategory.parking;
  late DateTime _date = widget.expense?.date ?? DateTime.now();

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final expense = Expense(
      id: widget.expense?.id ?? newId(),
      vehicleId: widget.vehicleId,
      category: _category,
      cents: (double.parse(_amount.text) * 100).round(),
      date: _date,
      note: _note.text.trim(),
    );
    final cubit = context.read<CollectionCubit<Expense>>();
    widget.expense == null ? cubit.add(expense) : cubit.update(expense);
    context
      ..pop<void>()
      ..toast('${_category.label} saved');
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: widget.expense == null ? 'New expense' : 'Edit expense',
    formKey: _form,
    onSave: _save,
    deleteLabel: 'Delete expense',
    onDelete: widget.expense == null
        ? null
        : () => context
            ..removeWithUndo<Expense>(widget.expense!, 'Expense deleted')
            ..pop<void>(),
    children: [
      GridView.count(
        crossAxisCount: 4,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.92,
        children: [
          for (final category in CostCategory.manual)
            _CategoryTile(
              category: category,
              isSelected: category == _category,
              onTap: () => setState(() => _category = category),
            ),
        ],
      ),
      NumberField(
        controller: _amount,
        label: 'Amount',
        unit: context.prefs.symbol,
        min: 0.01,
        max: 1000000,
      ),
      DateField(
        label: 'Date',
        value: _date,
        onChanged: (date) => setState(() => _date = date),
      ),
      TextFormField(
        controller: _note,
        maxLength: 60,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Note'),
      ),
    ],
  );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final CostCategory category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tone = readable(context, categoryColor(category));
    return Semantics(
      selected: isSelected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            color: isSelected
                ? tone.withValues(alpha: 0.13)
                : context.colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? tone : context.colors.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(categoryIcon(category), color: tone),
              const SizedBox(height: 6),
              Text(
                category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
