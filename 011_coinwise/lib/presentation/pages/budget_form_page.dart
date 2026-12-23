import 'package:coinwise/core/core.dart';

import '../../domain/budget.dart';
import '../../domain/category.dart';
import '../books_context.dart';
import '../widgets/category_icon.dart';
import '../widgets/category_picker.dart';
import '../widgets/form_fields.dart';

/// Creates a budget, or edits [budget].
class BudgetFormPage extends StatefulWidget {
  const BudgetFormPage({super.key, this.budget, this.categoryId});

  final Budget? budget;

  /// Preselected category for a new budget.
  final String? categoryId;

  @override
  State<BudgetFormPage> createState() => _BudgetFormPageState();
}

class _BudgetFormPageState extends State<BudgetFormPage> {
  final _form = GlobalKey<FormState>();
  late final _limit = TextEditingController(
    text: AmountField.textOf(widget.budget?.limit),
  );
  late String? _category = widget.budget?.categoryId ?? widget.categoryId;
  late double _alertAt = widget.budget?.alertAt ?? 0.8;
  late bool _rollover = widget.budget?.rollover ?? false;

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save(String categoryId) async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Budget>>();
    final budget = Budget(
      id: widget.budget?.id ?? newId(),
      categoryId: categoryId,
      limit: AmountField.parse(_limit.text),
      alertAt: _alertAt,
      rollover: _rollover,
    );
    final saved = await (widget.budget == null
        ? cubit.add(budget)
        : cubit.update(budget));
    if (saved && mounted) context.pop<void>();
  }

  Future<void> _delete() async {
    final cubit = context.read<CollectionCubit<Budget>>();
    final budget = widget.budget!;
    if (!await cubit.remove(budget.id) || !mounted) return;
    context
      ..undoable('Budget deleted', () => cubit.add(budget))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final books = context.watchBooks();
    final prefs = context.watchPreferences();
    final options = books.unbudgeted;
    final categoryId = _category ?? options.firstOrNull?.id;
    if (categoryId == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('New budget')),
        body: const EmptyState(
          icon: Icons.done_all_rounded,
          title: 'Every category has a budget',
          message: 'Edit one from the Plan tab, or add a category first.',
        ),
      );
    }
    final Category category = books.category(categoryId);
    final average = books.averageSpend(
      categoryId,
      prefs.periodOf(DateTime.now()),
    );
    // Rounded up to a multiple of ten, which is how people budget.
    final suggestion = (average / 10).ceil() * 10.0;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.budget == null ? 'New budget' : 'Edit budget'),
        actions: [
          if (widget.budget != null)
            IconButton(
              tooltip: 'Delete budget',
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            if (widget.budget == null)
              CategoryPicker(
                categories: options,
                selectedId: categoryId,
                onSelected: (id) => setState(() => _category = id),
              )
            else
              Row(
                children: [
                  CategoryIcon(category),
                  const SizedBox(width: Gap.md),
                  Expanded(
                    child: Text(category.name, style: context.text.titleLarge),
                  ),
                ],
              ),
            const SizedBox(height: Gap.lg),
            AmountField(controller: _limit, label: 'Monthly limit', min: 1),
            const SizedBox(height: Gap.sm),
            if (average > 0)
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'You spent ${prefs.money(average)} a month on average '
                      'over the last three.',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(
                      () => _limit.text = AmountField.textOf(suggestion),
                    ),
                    child: Text('Use ${prefs.money(suggestion, whole: true)}'),
                  ),
                ],
              ),
            const SizedBox(height: Gap.lg),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Warn me at ${Fmt.percent(_alertAt)}',
                    style: context.text.titleSmall,
                  ),
                  Slider(
                    value: _alertAt,
                    min: 0.5,
                    max: 0.95,
                    divisions: 9,
                    label: Fmt.percent(_alertAt),
                    onChanged: (value) => setState(() => _alertAt = value),
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Carry over what is left'),
                    subtitle: const Text(
                      'Unspent money raises next month\'s limit.',
                    ),
                    value: _rollover,
                    onChanged: (value) => setState(() => _rollover = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(
              onPressed: () => _save(categoryId),
              child: const Text('Save budget'),
            ),
          ],
        ),
      ),
    );
  }
}
