import 'dart:async';

import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/pin.dart';
import '../cubits/lock_cubit.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/document_list.dart';
import '../widgets/pin_pad.dart';

/// Locked documents behind a PIN. Asks for one on first use.
class VaultPage extends StatefulWidget {
  const VaultPage({super.key});

  @override
  State<VaultPage> createState() => _VaultPageState();
}

class _VaultPageState extends State<VaultPage> {
  late final Timer _timer;
  String? _firstPin;
  bool _isChanging = false;

  @override
  void initState() {
    super.initState();
    // Closes the vault on time and counts down a blocked keypad.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _choose(String pin) {
    final problem = pinProblem(pin);
    if (problem != null) {
      context.toast(problem);
      return;
    }
    if (_firstPin == null) {
      setState(() => _firstPin = pin);
      return;
    }
    if (_firstPin != pin) {
      setState(() => _firstPin = null);
      context.toast('The PINs did not match. Start again.');
      return;
    }
    context.read<LockCubit>().choose(pin);
    setState(() {
      _firstPin = null;
      _isChanging = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lock = context.watch<LockCubit>().state;
    final now = DateTime.now();
    final isOpen = lock.isOpenAt(now, context.prefs.lockMinutes);
    if (!lock.hasPin || isOpen && _isChanging) {
      return Scaffold(
        appBar: AppBar(title: const Text('Vault')),
        body: PinPad(
          key: ValueKey('choose_${_firstPin != null}'),
          title: _firstPin == null ? 'Choose a PIN' : 'Repeat the PIN',
          message: _firstPin == null
              ? 'Locked papers disappear from folders, search and home.'
              : 'Type the same four digits again.',
          onComplete: _choose,
        ),
      );
    }
    if (!isOpen) {
      final isBlocked = lock.isBlockedAt(now);
      return Scaffold(
        appBar: AppBar(title: const Text('Vault')),
        body: PinPad(
          key: ValueKey('open_${lock.failures}_$isBlocked'),
          title: 'Enter your PIN',
          message: isBlocked
              ? 'Too many attempts. Wait '
                    '${lock.blockedUntil!.difference(now).inSeconds + 1} s.'
              : lock.failures > 0
              ? 'Wrong PIN. ${PinLock.maxFailures - lock.failures} tries left.'
              : 'Your papers stay hidden until you open the vault.',
          isError: isBlocked || lock.failures > 0,
          onComplete: isBlocked ? null : context.read<LockCubit>().attempt,
        ),
      );
    }
    return _OpenVault(onChangePin: () => setState(() => _isChanging = true));
  }
}

class _OpenVault extends StatelessWidget {
  const _OpenVault({required this.onChangePin});

  final VoidCallback onChangePin;

  @override
  Widget build(BuildContext context) {
    final documents = context
        .watch<CollectionCubit<ScanDocument>>()
        .items
        .where((d) => d.isLocked && !d.isDeleted)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vault'),
        actions: [
          IconButton(
            tooltip: 'Change PIN',
            onPressed: onChangePin,
            icon: const Icon(Icons.password_rounded),
          ),
          IconButton(
            tooltip: 'Lock now',
            onPressed: context.read<LockCubit>().lock,
            icon: const Icon(Icons.lock_outline_rounded),
          ),
        ],
      ),
      body: documents.isEmpty
          ? const EmptyState(
              icon: Icons.lock_open_rounded,
              title: 'The vault is empty',
              message: 'Open a document and choose "Lock in vault".',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                DocumentList(documents: documents),
                const SizedBox(height: 18),
                Text(
                  'Locks again after ${context.prefs.lockMinutes} min.',
                  textAlign: TextAlign.center,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
    );
  }
}
