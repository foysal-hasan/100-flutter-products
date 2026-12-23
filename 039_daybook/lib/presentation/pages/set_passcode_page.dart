import 'package:daybook/core/core.dart';

import '../cubits/lock_cubit.dart';
import '../widgets/passcode_pad.dart';

class SetPasscodePage extends StatefulWidget {
  const SetPasscodePage({super.key});

  @override
  State<SetPasscodePage> createState() => _SetPasscodePageState();
}

class _SetPasscodePageState extends State<SetPasscodePage> {
  String? _first;

  String? _complete(String code) {
    if (_first == null) {
      setState(() => _first = code);
      return null;
    }
    if (_first != code) {
      setState(() => _first = null);
      return 'Codes did not match. Start again.';
    }
    context.read<LockCubit>().setCode(code);
    context.pop();
    return null;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: PasscodePad(
      title: _first == null ? 'Choose a passcode' : 'Repeat the passcode',
      onComplete: _complete,
    ),
  );
}
