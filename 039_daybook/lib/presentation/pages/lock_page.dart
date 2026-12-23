import 'package:daybook/core/core.dart';

import '../cubits/lock_cubit.dart';
import '../widgets/passcode_pad.dart';

/// Covers the whole app, including pushed pages, while the diary is locked.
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
    _lifecycle = AppLifecycleListener(onHide: context.read<LockCubit>().lock);
    if (context.read<LockCubit>().state.locked) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showLock());
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _showLock() {
    if (mounted) context.push<void>(const LockPage());
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<LockCubit, DiaryLock>(
    listenWhen: (before, after) => !before.locked && after.locked,
    listener: (_, _) => _showLock(),
    builder: (_, state) =>
        Offstage(offstage: state.locked, child: widget.child),
  );
}

class LockPage extends StatelessWidget {
  const LockPage({super.key});

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      body: SafeArea(
        child: PasscodePad(
          title: 'Your diary is locked',
          onComplete: (code) {
            final error = context.read<LockCubit>().unlock(code);
            if (error == null) context.pop();
            return error;
          },
        ),
      ),
    ),
  );
}
