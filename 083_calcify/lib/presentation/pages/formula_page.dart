import 'package:calcify/core/core.dart';

import '../../domain/calculation.dart';
import '../../domain/expression.dart';
import '../../domain/formula.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/shared.dart';
import 'formula_form.dart';

/// Fills in a formula and shows its result as the user types.
class FormulaPage extends StatefulWidget {
  const FormulaPage({super.key, required this.id});

  final String id;

  @override
  State<FormulaPage> createState() => _FormulaPageState();
}

class _FormulaPageState extends State<FormulaPage> with NumberInputs {
  void _delete(Formula formula) {
    final cubit = context.read<CollectionCubit<Formula>>()..remove(formula.id);
    context
      ..showUndo('${formula.name} deleted', () => cubit.add(formula))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final formula = context.watch<CollectionCubit<Formula>>().byId(widget.id);
    if (formula == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.functions_rounded,
          title: 'Formula removed',
        ),
      );
    }
    final degrees = context.select((SettingsCubit c) => c.state.degrees);
    for (final input in formula.inputs) {
      controllerOf(input.name, '');
    }
    final values = {
      for (final input in formula.inputs) input.name: ?numberOf(input.name),
    };
    double? result;
    String? error;
    try {
      result = formula.run(values, degrees: degrees);
    } on FormatException catch (failure) {
      error = failure.message;
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(formula.name),
        actions: [
          if (formula.isCustom) ...[
            IconButton(
              tooltip: 'Edit formula',
              onPressed: () =>
                  context.push<void>(FormulaFormPage(formula: formula)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Delete formula',
              onPressed: () => _delete(formula),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          ],
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            formula.expression,
            style: context.text.headlineSmall
                ?.copyWith(color: context.colors.primary)
                .maths,
          ),
          const SizedBox(height: 20),
          for (final input in formula.inputs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: numberField(
                input.name,
                '${input.label} (${input.name})',
                suffix: input.unit.isEmpty ? null : input.unit,
              ),
            ),
          const SizedBox(height: 8),
          if (error != null)
            InputHint(error)
          else if (result == null)
            InputHint(
              values.isEmpty
                  ? 'Fill in the values to see the result.'
                  : '${formula.inputs.length - values.length} more to fill in.',
            )
          else ...[
            AnswerCard(
              label: formula.name,
              value: '${context.shown(result, decimals: 6)} ${formula.unit}'
                  .trim(),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                context
                  ..record(
                    Calculation(
                      id: newId(),
                      expression: formula.substituted(values),
                      result: formatResult(result!),
                      createdAt: DateTime.now(),
                      note: formula.name,
                    ),
                  )
                  ..toast('Saved to history');
              },
              icon: const Icon(Icons.history_rounded),
              label: const Text('Save to history'),
            ),
          ],
        ],
      ),
    );
  }
}
