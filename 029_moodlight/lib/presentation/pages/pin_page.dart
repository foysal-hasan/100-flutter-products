import 'package:flutter/services.dart';
import 'package:moodlight/core/core.dart';

import '../cubits/lock_cubit.dart';

/// Keypad for a four-digit PIN.
class PinPage extends StatefulWidget {
  const PinPage({
    super.key,
    required this.title,
    required this.message,
    required this.onComplete,
    this.footer,
  });

  final String title;
  final String message;

  /// Called with the full PIN. A returned text is shown as an error and clears
  /// the input.
  final String? Function(String pin) onComplete;
  final Widget? footer;

  @override
  State<PinPage> createState() => _PinPageState();
}

class _PinPageState extends State<PinPage> {
  String _pin = '';
  String? _error;

  void _press(String digit) {
    if (_pin.length == LockCubit.pinLength) return;
    HapticFeedback.selectionClick();
    final next = _pin + digit;
    if (next.length < LockCubit.pinLength) {
      return setState(() {
        _pin = next;
        _error = null;
      });
    }
    final error = widget.onComplete(next);
    if (!mounted) return;
    setState(() {
      _pin = '';
      _error = error;
    });
  }

  void _erase() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: Navigator.of(context).canPop() ? AppBar() : null,
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 300,
            child: Column(
              children: [
                Icon(
                  Icons.lock_rounded,
                  size: 36,
                  color: context.colors.primary,
                ),
                const SizedBox(height: 14),
                Text(widget.title, style: context.text.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  _error ?? widget.message,
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge?.copyWith(
                    color: _error == null
                        ? context.colors.onSurfaceVariant
                        : context.colors.error,
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 18,
                  children: [
                    for (var i = 0; i < LockCubit.pinLength; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < _pin.length
                              ? context.colors.primary
                              : Colors.transparent,
                          border: Border.all(
                            color: context.colors.primary,
                            width: 2,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 26),
                for (final row in const ['123', '456', '789', ' 0<'])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final key in row.split(''))
                          SizedBox.square(
                            dimension: 72,
                            child: switch (key) {
                              ' ' => null,
                              '<' => IconButton(
                                tooltip: 'Delete digit',
                                onPressed: _erase,
                                icon: const Icon(Icons.backspace_outlined),
                              ),
                              _ => _Key(digit: key, onTap: () => _press(key)),
                            },
                          ),
                      ],
                    ),
                  ),
                ?widget.footer,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Key extends StatelessWidget {
  const _Key({required this.digit, required this.onTap});

  final String digit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surfaceContainerLow,
    shape: CircleBorder(side: BorderSide(color: context.colors.outlineVariant)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Center(child: Text(digit, style: context.text.headlineSmall)),
    ),
  );
}
