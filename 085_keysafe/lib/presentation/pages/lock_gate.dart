import 'dart:async';

import 'package:keysafe/core/core.dart';

import '../cubits/lock_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/pin_pad.dart';

/// Shows the PIN screen while locked, and locks after the app was hidden for
/// the chosen time.
class LockGate extends StatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> {
  late final AppLifecycleListener _lifecycle;
  DateTime? _hiddenAt;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _hide, onShow: _show);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  int get _delay => context.read<SettingsCubit>().state.lockDelay;

  void _hide() {
    _hiddenAt = DateTime.now();
    if (_delay == 0) context.read<LockCubit>().lock();
  }

  void _show() {
    final hiddenAt = _hiddenAt;
    if (hiddenAt == null) return;
    if (DateTime.now().difference(hiddenAt).inSeconds >= _delay) {
      context.read<LockCubit>().lock();
    }
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<LockCubit, VaultLockState>(
    listenWhen: (before, after) => !before.isLocked && after.isLocked,
    listener: (context, _) =>
        Navigator.of(context).popUntil((route) => route.isFirst),
    builder: (context, state) =>
        state.isLocked ? _LockScreen(state) : widget.child,
  );
}

class _LockScreen extends StatefulWidget {
  const _LockScreen(this.state);

  final VaultLockState state;

  @override
  State<_LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<_LockScreen> {
  /// Keeps the waiting time on screen up to date.
  late final Timer _ticker = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _ticker;
  }

  @override
  void dispose() {
    _ticker.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wait =
        widget.state.retryAt?.difference(DateTime.now()).inSeconds ?? -1;
    final isBlocked = wait >= 0;
    final message = isBlocked
        ? 'Too many attempts. Try again in ${wait + 1} s.'
        : widget.state.failures > 0
        ? 'Wrong PIN. Try again.'
        : 'Enter your PIN';
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: const Color(0xFF172554),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    size: 44,
                    color: Color(0xFF34D399),
                  ),
                ),
                const SizedBox(height: 18),
                Text('KeySafe is locked', style: context.text.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge?.copyWith(
                    color: isBlocked || widget.state.failures > 0
                        ? context.colors.error
                        : context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 28),
                IgnorePointer(
                  ignoring: isBlocked,
                  child: Opacity(
                    opacity: isBlocked ? 0.35 : 1,
                    child: PinPad(
                      onCompleted: context.read<LockCubit>().unlock,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
