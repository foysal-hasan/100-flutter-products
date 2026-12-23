import 'package:mathsprint/core/core.dart';

class NumberPad extends StatelessWidget {
  const NumberPad({
    super.key,
    required this.isCalculator,
    required this.onDigit,
    required this.onErase,
    required this.onSubmit,
  });

  /// Starts with 7 8 9 instead of 1 2 3.
  final bool isCalculator;
  final ValueChanged<String> onDigit;
  final VoidCallback onErase;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    const rows = ['123', '456', '789'];
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        for (final row in [...isCalculator ? rows.reversed : rows, '<0>'])
          Row(
            spacing: 8,
            children: [
              for (final key in row.split(''))
                Expanded(
                  child: switch (key) {
                    '<' => _Key(
                      label: 'Erase',
                      onTap: onErase,
                      color: context.colors.outlineVariant,
                      child: const Icon(Icons.backspace_outlined),
                    ),
                    '>' => _Key(
                      label: 'Check answer',
                      onTap: onSubmit,
                      color: context.colors.primary,
                      child: Icon(
                        Icons.check_rounded,
                        color: context.colors.onPrimary,
                      ),
                    ),
                    _ => _Key(
                      key: ValueKey('digit_$key'),
                      label: key,
                      onTap: () => onDigit(key),
                      color: context.colors.surfaceContainerLow,
                      child: Text(
                        key,
                        style: context.text.headlineSmall?.copyWith(
                          fontSize: 26,
                        ),
                      ),
                    ),
                  },
                ),
            ],
          ),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    super.key,
    required this.label,
    required this.onTap,
    required this.color,
    required this.child,
  });

  final String label;
  final VoidCallback onTap;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: context.colors.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        // Reacts on touch down, which keeps fast typing in step.
        onTapDown: (_) => onTap(),
        onTap: () {},
        child: SizedBox(height: 56, child: Center(child: child)),
      ),
    ),
  );
}
