import 'package:posly/core/core.dart';

/// Money keypad: digits fill in from the right, like a card terminal.
class Keypad extends StatelessWidget {
  const Keypad({
    super.key,
    required this.cents,
    required this.onChanged,
    this.max = 9999999,
  });

  final int cents;
  final ValueChanged<int> onChanged;
  final int max;

  static const _keys = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['00', '0', '⌫'],
  ];

  void _press(String key) {
    final next = key == '⌫' ? cents ~/ 10 : int.parse('$cents$key');
    if (next <= max) onChanged(next);
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      for (final row in _keys)
        Row(
          spacing: 8,
          children: [
            for (final key in row)
              Expanded(
                child: Material(
                  color: context.colors.surfaceContainerLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: context.colors.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _press(key),
                    onLongPress: key == '⌫' ? () => onChanged(0) : null,
                    child: SizedBox(
                      height: 52,
                      child: Center(
                        child: key == '⌫'
                            ? const Icon(
                                Icons.backspace_outlined,
                                semanticLabel: 'Delete digit',
                              )
                            : Text(key, style: context.text.titleLarge),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
    ],
  );
}
