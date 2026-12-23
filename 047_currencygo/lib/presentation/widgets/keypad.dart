import 'package:currencygo/core/core.dart';

import '../../domain/calculator.dart';
import '../cubits/converter_cubit.dart';

/// Calculator keypad bound to the [ConverterCubit].
class Keypad extends StatelessWidget {
  const Keypad({super.key});

  static const _rows = [
    ['7', '8', '9', '÷'],
    ['4', '5', '6', '×'],
    ['1', '2', '3', '-'],
    ['.', '0', backspace, '+'],
  ];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ConverterCubit>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
      child: Column(
        children: [
          for (final row in _rows)
            Row(
              children: [
                for (final key in row)
                  Expanded(
                    child: _Key(
                      label: key,
                      onTap: () => cubit.press(key),
                      onLongPress: key == backspace ? cubit.clear : null,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  _Key({required this.label, required this.onTap, this.onLongPress})
    : super(key: ValueKey('key_$label'));

  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final isOperator = operators.contains(label);
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: isOperator
            ? context.colors.primary.withValues(alpha: 0.12)
            : context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          onLongPress: onLongPress,
          child: SizedBox(
            height: 46,
            child: Center(
              child: label == backspace
                  ? const Icon(
                      Icons.backspace_outlined,
                      size: 22,
                      semanticLabel: 'Delete digit, hold to clear',
                    )
                  : Text(
                      label == '-' ? '−' : label,
                      style: context.text.titleLarge?.copyWith(
                        color: isOperator ? context.colors.primary : null,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
