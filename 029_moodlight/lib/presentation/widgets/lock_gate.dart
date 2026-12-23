import 'package:moodlight/core/core.dart';

import '../cubits/lock_cubit.dart';
import '../pages/pin_page.dart';

/// Covers the app while it is locked, and locks it when it leaves the screen.
class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final lock = context.read<LockCubit>();
    _lifecycle = AppLifecycleListener(
      onHide: () {
        if (!lock.state.hasPin) return;
        Navigator.of(context).popUntil((route) => route.isFirst);
        lock.lock();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<LockCubit, PinLockState>(
    builder: (context, state) => state.isLocked
        ? PinPage(
            title: 'Welcome back',
            message: 'Enter your PIN to open the journal.',
            onComplete: (pin) => context.read<LockCubit>().unlock(pin)
                ? null
                : 'That PIN is not right',
            footer: TextButton(
              onPressed: context.read<AccountCubit>().signOut,
              child: const Text('Forgot it? Sign out'),
            ),
          )
        : widget.child,
  );
}
