import 'package:keysafe/core/core.dart';

import '../cubits/lock_cubit.dart';

class PinPad extends StatefulWidget {
  const PinPad({super.key, required this.onCompleted});

  final ValueChanged<String> onCompleted;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';

  void _press(String digit) {
    final next = _pin + digit;
    if (next.length < LockCubit.pinLength) {
      setState(() => _pin = next);
      return;
    }
    setState(() => _pin = '');
    widget.onCompleted(next);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          for (var i = 0; i < LockCubit.pinLength; i++)
            Icon(
              i < _pin.length ? Icons.circle : Icons.circle_outlined,
              size: 16,
              color: context.colors.primary,
            ),
        ],
      ),
      const SizedBox(height: 24),
      for (final row in const ['123', '456', '789', ' 0<'])
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final key in row.split(''))
              SizedBox(
                width: 84,
                height: 64,
                child: switch (key) {
                  ' ' => null,
                  '<' => IconButton(
                    tooltip: 'Delete digit',
                    onPressed: _pin.isEmpty
                        ? null
                        : () => setState(
                            () => _pin = _pin.substring(0, _pin.length - 1),
                          ),
                    icon: const Icon(Icons.backspace_outlined),
                  ),
                  _ => TextButton(
                    key: ValueKey('pin_$key'),
                    onPressed: () => _press(key),
                    child: Text(key, style: context.text.headlineSmall),
                  ),
                },
              ),
          ],
        ),
    ],
  );
}
