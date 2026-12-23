import 'package:keysafe/core/core.dart';

import '../../domain/password.dart';
import 'pin_pad.dart';

/// Asks for a new PIN twice. Pops it when both match.
class PinSetup extends StatefulWidget {
  const PinSetup({super.key});

  @override
  State<PinSetup> createState() => _PinSetupState();
}

class _PinSetupState extends State<PinSetup> {
  String? _first;
  String? _problem;

  void _complete(String pin) {
    if (_first == pin) {
      context.pop(pin);
      return;
    }
    setState(() {
      if (_first != null) {
        _problem = 'The PINs did not match. Start again.';
        _first = null;
      } else if (isObviousPin(pin)) {
        _problem = 'Too easy to guess. Choose another.';
      } else {
        _problem = null;
        _first = pin;
      }
    });
  }

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      children: [
        Text(
          _first == null ? 'Choose a PIN' : 'Repeat the PIN',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          _problem ?? 'Use a PIN you use nowhere else.',
          style: context.text.bodyMedium?.copyWith(
            color: _problem == null
                ? context.colors.onSurfaceVariant
                : context.colors.error,
          ),
        ),
        const SizedBox(height: 24),
        PinPad(onCompleted: _complete),
      ],
    ),
  );
}
