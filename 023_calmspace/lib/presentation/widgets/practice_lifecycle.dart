import 'package:calmspace/core/core.dart';

import '../cubits/practice_cubit.dart';

/// Keeps the practice clock right while the app is in the background, where
/// timers do not run.
class PracticeLifecycle extends StatefulWidget {
  const PracticeLifecycle({super.key, required this.child});

  final Widget child;

  @override
  State<PracticeLifecycle> createState() => _PracticeLifecycleState();
}

class _PracticeLifecycleState extends State<PracticeLifecycle> {
  late final AppLifecycleListener _listener;
  DateTime? _leftAt;
  int _elapsedAtLeave = 0;

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onHide: _left, onShow: _returned);
  }

  void _left() {
    _leftAt = DateTime.now();
    _elapsedAtLeave = context.read<PracticeCubit>().state.elapsed;
  }

  void _returned() {
    final leftAt = _leftAt;
    if (leftAt == null) return;
    _leftAt = null;
    final cubit = context.read<PracticeCubit>();
    // Subtract whatever the timer still managed to count.
    final counted = cubit.state.elapsed - _elapsedAtLeave;
    cubit.catchUp(
      DateTime.now().difference(leftAt) - Duration(seconds: counted),
    );
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
