import 'package:calcify/core/core.dart';

import '../../domain/calculation.dart';
import '../../domain/expression.dart';
import '../cubits/calculator_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/shared.dart';

class VariablesPage extends StatelessWidget {
  const VariablesPage({super.key});

  void _remove(BuildContext context, Variable variable) {
    final cubit = context.read<CollectionCubit<Variable>>()
      ..remove(variable.id);
    context.showUndo('${variable.name} deleted', () => cubit.add(variable));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Variables')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.sheet<void>((_) => const VariableForm()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New variable'),
    ),
    body: CollectionView<Variable>(
      empty: const EmptyState(
        icon: Icons.data_object_rounded,
        title: 'No variables yet',
        message:
            'Name a number once, such as rent or vat, and use it everywhere.',
      ),
      builder: (context, variables) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        itemCount: variables.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final variable = variables[i];
          return AppCard(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
            onTap: () =>
                context.sheet<void>((_) => VariableForm(variable: variable)),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(variable.name, style: context.text.titleMedium),
                      if (variable.note.isNotEmpty)
                        Text(
                          variable.note,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                Text(
                  context.shown(variable.value),
                  style: context.text.titleLarge?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
                IconButton(
                  tooltip: 'Delete ${variable.name}',
                  onPressed: () => _remove(context, variable),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}

/// Value accepts any expression, so `1200×12` works. A new variable starts with
/// the last answer.
class VariableForm extends StatefulWidget {
  const VariableForm({super.key, this.variable});

  final Variable? variable;

  @override
  State<VariableForm> createState() => _VariableFormState();
}

class _VariableFormState extends State<VariableForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.variable?.name);
  late final _note = TextEditingController(text: widget.variable?.note);
  late final _value = TextEditingController(
    text: switch (widget.variable?.value ??
        context.read<CalculatorCubit>().state.answer) {
      null => '',
      final value => formatResult(value),
    },
  );

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    _value.dispose();
    super.dispose();
  }

  double _evaluate(String text) => evaluate(
    text.toLowerCase().replaceAll(',', ''),
    degrees: context.read<SettingsCubit>().state.degrees,
    variables: variableMap(
      context.read<CollectionCubit<Variable>>().items.where(
        (v) => v.id != widget.variable?.id,
      ),
    ),
  );

  String? _valueError(String? text) {
    try {
      _evaluate(text ?? '');
      return null;
    } on FormatException catch (error) {
      return error.message;
    }
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Variable>>();
    final variable = Variable(
      id: widget.variable?.id ?? newId(),
      name: _name.text.trim(),
      value: _evaluate(_value.text),
      note: _note.text.trim(),
    );
    widget.variable == null ? cubit.add(variable) : cubit.update(variable);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.variable == null ? 'New variable' : 'Edit variable',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          autocorrect: false,
          decoration: const InputDecoration(
            labelText: 'Name',
            helperText: 'Small letters, for example rent',
          ),
          validator: (v) => variableNameError((v ?? '').trim(), [
            for (final other in context.read<CollectionCubit<Variable>>().items)
              if (other.id != widget.variable?.id) other.name,
          ]),
        ),
        TextFormField(
          controller: _value,
          decoration: const InputDecoration(labelText: 'Value or expression'),
          validator: _valueError,
        ),
        TextFormField(
          controller: _note,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Note (optional)'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save variable')),
      ],
    ),
  );
}
