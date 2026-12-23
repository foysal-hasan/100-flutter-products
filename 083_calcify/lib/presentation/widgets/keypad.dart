import 'package:calcify/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/calculation.dart';
import '../../domain/expression.dart';
import '../cubits/calculator_cubit.dart';
import '../cubits/settings_cubit.dart';
import 'shared.dart';

class Keypad extends StatelessWidget {
  const Keypad({super.key, required this.scientific});

  final bool scientific;

  static const _science = [
    ['sin', 'cos', 'tan', 'ln', 'log'],
    ['asin', 'acos', 'atan', '√', '^'],
    ['π', 'e', '!', '(', ')'],
  ];

  static const _basic = [
    ['C', '( )', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['0', '.', '⌫', '='],
  ];

  void _press(BuildContext context, String key) {
    final cubit = context.read<CalculatorCubit>();
    if (context.read<SettingsCubit>().state.hasHaptics) {
      HapticFeedback.selectionClick();
    }
    switch (key) {
      case 'C':
        cubit.clear();
      case '⌫':
        cubit.backspace();
      case '( )':
        cubit.bracket();
      case '=':
        final entry = cubit.submit(
          degrees: context.read<SettingsCubit>().state.degrees,
          variables: variableMap(
            context.read<CollectionCubit<Variable>>().items,
          ),
        );
        if (entry != null) context.record(entry);
      default:
        cubit.input(functionNames.contains(key) ? '$key(' : key);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      if (scientific)
        for (final row in _science)
          Expanded(
            flex: 2,
            child: _KeyRow(
              keys: row,
              small: true,
              onPressed: (k) => _press(context, k),
            ),
          ),
      for (final row in _basic)
        Expanded(
          flex: 3,
          child: _KeyRow(keys: row, onPressed: (k) => _press(context, k)),
        ),
    ],
  );
}

class _KeyRow extends StatelessWidget {
  const _KeyRow({
    required this.keys,
    required this.onPressed,
    this.small = false,
  });

  final List<String> keys;
  final ValueChanged<String> onPressed;
  final bool small;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      for (final key in keys)
        Expanded(
          child: _Key(
            label: key,
            small: small,
            onPressed: () => onPressed(key),
          ),
        ),
    ],
  );
}

class _Key extends StatelessWidget {
  const _Key({
    required this.label,
    required this.small,
    required this.onPressed,
  });

  final String label;
  final bool small;
  final VoidCallback onPressed;

  static const _names = {
    '⌫': 'Backspace',
    'C': 'Clear',
    '=': 'Equals',
    '( )': 'Bracket',
  };

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final isEquals = label == '=';
    final isOperator = const {
      '÷',
      '×',
      '−',
      '+',
      '%',
      'C',
      '( )',
    }.contains(label);
    final background = isEquals
        ? scheme.primary
        : isOperator || small
        ? scheme.primary.withValues(alpha: 0.14)
        : scheme.surfaceContainerLow;
    final foreground = isEquals
        ? scheme.onPrimary
        : isOperator
        ? scheme.primary
        : scheme.onSurface;
    return Material(
      key: ValueKey('key_$label'),
      color: background,
      borderRadius: BorderRadius.circular(small ? 14 : 22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: label == '⌫'
                ? Icon(
                    Icons.backspace_outlined,
                    color: foreground,
                    semanticLabel: _names[label],
                  )
                : Text(
                    label,
                    semanticsLabel: _names[label],
                    style:
                        (small
                                ? context.text.titleMedium
                                : context.text.headlineSmall)
                            ?.copyWith(color: foreground)
                            .maths,
                  ),
          ),
        ),
      ),
    );
  }
}
