import 'package:scanvault/core/core.dart';

/// Four-digit keypad. Null [onComplete] disables it.
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.message,
    required this.onComplete,
    this.isError = false,
  });

  final String title;
  final String message;
  final ValueChanged<String>? onComplete;
  final bool isError;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';

  void _press(String digit) {
    setState(() => _pin += digit);
    if (_pin.length < 4) return;
    final pin = _pin;
    setState(() => _pin = '');
    widget.onComplete!(pin);
  }

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 300),
        child: Column(
          children: [
            Icon(Icons.lock_rounded, size: 40, color: context.colors.primary),
            const SizedBox(height: 14),
            Text(widget.title, style: context.text.headlineSmall),
            const SizedBox(height: 6),
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(
                color: widget.isError
                    ? context.colors.error
                    : context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 18,
              children: [
                for (var i = 0; i < 4; i++)
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < _pin.length ? context.colors.primary : null,
                      border: Border.all(
                        color: context.colors.primary,
                        width: 2,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            for (final row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              ['', '0', '<'],
            ])
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final key in row)
                    SizedBox(
                      width: 76,
                      height: 66,
                      child: switch (key) {
                        '' => null,
                        '<' => IconButton(
                          tooltip: 'Delete digit',
                          onPressed: _pin.isEmpty
                              ? null
                              : () => setState(
                                  () =>
                                      _pin = _pin.substring(0, _pin.length - 1),
                                ),
                          icon: const Icon(Icons.backspace_outlined),
                        ),
                        _ => TextButton(
                          onPressed: widget.onComplete == null
                              ? null
                              : () => _press(key),
                          child: Text(
                            key,
                            style: context.text.headlineMedium?.copyWith(
                              color: widget.onComplete == null
                                  ? context.colors.outline
                                  : null,
                            ),
                          ),
                        ),
                      },
                    ),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}
