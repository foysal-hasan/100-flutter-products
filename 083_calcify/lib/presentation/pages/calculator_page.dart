import 'package:flutter/services.dart';
import 'package:calcify/core/core.dart';

import '../../domain/calculation.dart';
import '../../domain/number_style.dart';
import '../cubits/calculator_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/keypad.dart';
import '../widgets/shared.dart';
import 'settings.dart';
import 'variables_page.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  bool _scientific = false;

  Future<void> _copy(String text) async {
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text.replaceFirst('−', '-')));
    if (mounted) context.toast('Copied $text');
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CalculatorCubit>().state;
    final settings = context.watch<SettingsCubit>().state;
    final variables = context.watch<CollectionCubit<Variable>>().items;
    final preview = state.preview(
      degrees: settings.degrees,
      variables: variableMap(variables),
    );
    final result = preview ?? (state.isAnswer ? state.expression : '');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calcify'),
        actions: [
          if (_scientific)
            TextButton(
              onPressed: context.read<SettingsCubit>().toggleAngle,
              child: Text(settings.degrees ? 'DEG' : 'RAD'),
            ),
          IconButton(
            tooltip: _scientific ? 'Basic mode' : 'Scientific mode',
            isSelected: _scientific,
            onPressed: () => setState(() => _scientific = !_scientific),
            icon: const Icon(Icons.functions_rounded),
          ),
          IconButton(
            tooltip: 'Copy result',
            onPressed: result.isEmpty ? null : () => _copy(result),
            icon: const Icon(Icons.copy_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const CalcSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _Display(
                state: state,
                preview: preview,
                style: settings.style,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _NameStrip(variables: variables, hasAnswer: state.answer != null),
          const SizedBox(height: 10),
          Expanded(
            flex: _scientific ? 10 : 7,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Keypad(scientific: _scientific),
            ),
          ),
        ],
      ),
    );
  }
}

class _Display extends StatelessWidget {
  const _Display({
    required this.state,
    required this.preview,
    required this.style,
  });

  final CalculatorState state;
  final String? preview;
  final NumberStyle style;

  @override
  Widget build(BuildContext context) {
    final shown = state.expression.isEmpty
        ? '0'
        : state.isAnswer
        ? style
              .apply(state.expression.replaceFirst('−', '-'))
              .replaceFirst('-', '−')
        : style.isGrouped
        ? groupDigits(state.expression)
        : state.expression;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.bottomRight,
            child: Text(
              shown,
              key: const ValueKey('expression'),
              style: context.text.displayLarge?.copyWith(fontSize: 64).maths,
            ),
          ),
        ),
        SizedBox(
          height: 34,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              state.error ??
                  (preview == null
                      ? ' '
                      : '= ${style.apply(preview!).replaceFirst('-', '−')}'),
              style: context.text.headlineSmall?.copyWith(
                color: state.error == null
                    ? context.colors.primary
                    : context.colors.error,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Quick access to the last answer and saved variables.
class _NameStrip extends StatelessWidget {
  const _NameStrip({required this.variables, required this.hasAnswer});

  final List<Variable> variables;
  final bool hasAnswer;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CalculatorCubit>();
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final name in [
            if (hasAnswer) 'ans',
            for (final v in variables) v.name,
          ])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ActionChip(
                label: Text(name),
                visualDensity: VisualDensity.compact,
                onPressed: () => cubit.input(name),
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.data_object_rounded, size: 18),
            label: const Text('Variables'),
            visualDensity: VisualDensity.compact,
            onPressed: () => context.push<void>(const VariablesPage()),
          ),
        ],
      ),
    );
  }
}
