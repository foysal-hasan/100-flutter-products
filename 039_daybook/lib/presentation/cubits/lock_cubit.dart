import 'package:daybook/core/core.dart';

import '../../data/repositories.dart';

class DiaryLock extends Equatable {
  const DiaryLock({
    required this.enabled,
    required this.locked,
    this.failures = 0,
    this.blockedUntil,
  });

  final bool enabled;
  final bool locked;

  /// Wrong codes since the last success.
  final int failures;

  /// No code is accepted before this time.
  final DateTime? blockedUntil;

  @override
  List<Object?> get props => [enabled, locked, failures, blockedUntil];
}

class LockCubit extends Cubit<DiaryLock> {
  LockCubit(this._store)
    : super(
        DiaryLock(
          enabled: _store.read() != null,
          locked: _store.read() != null,
        ),
      );

  static const maxFailures = 5;
  static const pause = Duration(seconds: 30);

  final PasscodeStore _store;

  /// Returns an error message, or null when [code] opens the diary. Every
  /// fifth wrong code in a row blocks input for [pause].
  String? unlock(String code, {DateTime? now}) {
    final time = now ?? DateTime.now();
    final blockedUntil = state.blockedUntil;
    if (blockedUntil != null && time.isBefore(blockedUntil)) {
      final seconds = blockedUntil.difference(time).inSeconds + 1;
      return 'Too many attempts. Wait $seconds s';
    }
    if (code == _store.read()) {
      emit(const DiaryLock(enabled: true, locked: false));
      return null;
    }
    final failures = state.failures + 1;
    final blocks = failures % maxFailures == 0;
    emit(
      DiaryLock(
        enabled: true,
        locked: true,
        failures: failures,
        blockedUntil: blocks ? time.add(pause) : null,
      ),
    );
    return blocks
        ? 'Too many attempts. Wait ${pause.inSeconds} s'
        : 'Wrong passcode';
  }

  void lock() {
    if (state.enabled && !state.locked) {
      emit(const DiaryLock(enabled: true, locked: true));
    }
  }

  void setCode(String code) {
    _store.write(code);
    emit(const DiaryLock(enabled: true, locked: false));
  }

  void disable() {
    _store.write(null);
    emit(const DiaryLock(enabled: false, locked: false));
  }
}
