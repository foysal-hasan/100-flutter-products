import 'package:calcify/core/core.dart';

import '../../domain/expression.dart';
import '../../domain/formula.dart';
import '../widgets/shared.dart';

/// Creates or edits a custom formula. Input fields appear for every name used
/// in the expression.
class FormulaFormPage extends StatefulWidget {
  const FormulaFormPage({super.key, this.formula});

  final Formula? formula;

  @override
  State<FormulaFormPage> createState() => _FormulaFormPageState();
}

class _FormulaFormPageState extends State<FormulaFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.formula?.name);
  late final _unit = TextEditingController(text: widget.formula?.unit);
  late final _expression = TextEditingController(
    text: widget.formula?.expression,
  );
  late final _labels = {
    for (final input in widget.formula?.inputs ?? const <FormulaInput>[])
      input.name: TextEditingController(text: input.label),
  };

  @override
  void dispose() {
    for (final controller in [_name, _unit, _expression, ..._labels.values]) {
      controller.dispose();
    }
    super.dispose();
  }

  String get _source => _expression.text.toLowerCase().trim();

  void _save() {
    if (!_form.currentState!.validate()) return;
    final previous = {
      for (final input in widget.formula?.inputs ?? const <FormulaInput>[])
        input.name: input.unit,
    };
    final formula = Formula(
      id: widget.formula?.id ?? newId(),
      name: _name.text.trim(),
      category: FormulaCategory.mine,
      expression: _source,
      unit: _unit.text.trim(),
      isFavourite: widget.formula?.isFavourite ?? true,
      inputs: [
        for (final name in variablesIn(_source))
          FormulaInput(
            name,
            _labels[name]!.text.trim().isEmpty
                ? name
                : _labels[name]!.text.trim(),
            previous[name] ?? '',
          ),
      ],
    );
    final cubit = context.read<CollectionCubit<Formula>>();
    widget.formula == null ? cubit.add(formula) : cubit.update(formula);
    context
      ..pop<void>()
      ..toast('${formula.name} saved');
  }

  @override
  Widget build(BuildContext context) {
    final names = variablesIn(_source);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.formula == null ? 'New formula' : 'Edit formula'),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _save,
          child: const Text('Save formula'),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: Validators.required,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _expression,
              autocorrect: false,
              onChanged: (_) => setState(() {}),
              style: context.text.bodyLarge?.maths,
              decoration: const InputDecoration(
                labelText: 'Expression',
                hintText: '(w−n×p)÷(n+1)',
                helperText: 'Letters become the values you fill in',
              ),
              validator: (v) => formulaError((v ?? '').toLowerCase()),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _unit,
              decoration: const InputDecoration(
                labelText: 'Unit of the result (optional)',
              ),
            ),
            if (names.isNotEmpty) const SectionHeader('What each letter means'),
            for (final name in names)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 72,
                      child: Text(
                        name,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleLarge?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _labels.putIfAbsent(
                          name,
                          TextEditingController.new,
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
