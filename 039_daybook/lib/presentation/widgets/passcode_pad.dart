import 'package:daybook/core/core.dart';

/// Four-digit keypad. [onComplete] returns an error message, or null when accepted.
class PasscodePad extends StatefulWidget {
  const PasscodePad({super.key, required this.title, required this.onComplete});

  final String title;
  final String? Function(String code) onComplete;

  @override
  State<PasscodePad> createState() => _PasscodePadState();
}

class _PasscodePadState extends State<PasscodePad> {
  String _code = '';
  String? _error;

  void _press(String digit) {
    setState(() {
      _error = null;
      _code += digit;
    });
    if (_code.length < 4) return;
    final code = _code;
    final error = widget.onComplete(code);
    if (mounted) {
      setState(() {
        _code = '';
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: SizedBox(
        width: 264,
        child: Column(
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 36,
              color: context.colors.primary,
            ),
            const SizedBox(height: 12),
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: context.text.headlineSmall,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 14,
              children: [
                for (var i = 0; i < 4; i++)
                  Icon(
                    i < _code.length ? Icons.circle : Icons.circle_outlined,
                    size: 16,
                    color: context.colors.primary,
                  ),
              ],
            ),
            SizedBox(
              height: 40,
              child: Center(
                child: Text(
                  _error ?? '',
                  style: TextStyle(color: context.colors.error),
                ),
              ),
            ),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.end,
              children: [
                for (final d in const [
                  '1',
                  '2',
                  '3',
                  '4',
                  '5',
                  '6',
                  '7',
                  '8',
                  '9',
                  '0',
                ])
                  SizedBox.square(
                    dimension: 72,
                    child: OutlinedButton(
                      key: ValueKey('pad_$d'),
                      style: OutlinedButton.styleFrom(
                        shape: const CircleBorder(),
                      ),
                      onPressed: () => _press(d),
                      child: Text(d, style: context.text.titleLarge),
                    ),
                  ),
                SizedBox.square(
                  dimension: 72,
                  child: IconButton(
                    tooltip: 'Delete digit',
                    onPressed: _code.isEmpty
                        ? null
                        : () => setState(
                            () => _code = _code.substring(0, _code.length - 1),
                          ),
                    icon: const Icon(Icons.backspace_outlined),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
