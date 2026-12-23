import 'package:keysafe/core/core.dart';

class VaultLockState extends Equatable {
  const VaultLockState({
    required this.hasPin,
    required this.isLocked,
    this.failures = 0,
    this.retryAt,
  });

  final bool hasPin;
  final bool isLocked;
  final int failures;
  final DateTime? retryAt;

  @override
  List<Object?> get props => [hasPin, isLocked, failures, retryAt];
}

/// Demo PIN gate. The PIN is kept as plain text in local preferences.
class LockCubit extends Cubit<VaultLockState> {
  LockCubit(this._services)
    : super(
        VaultLockState(
          hasPin: _services.preferences.containsKey(_key(_services)),
          isLocked: _services.preferences.containsKey(_key(_services)),
          failures: _services.preferences.getInt(_failuresKey(_services)) ?? 0,
          retryAt: _storedRetry(_services),
        ),
      );

  static const pinLength = 4;
  static const _maxFailures = 5;
  static const _penalty = Duration(seconds: 30);

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.pin';

  static String _failuresKey(AppServices s) => '${s.namespace}.pinFailures';
  static String _retryKey(AppServices s) => '${s.namespace}.pinRetryAt';

  static DateTime? _storedRetry(AppServices s) {
    final stored = s.preferences.getInt(_retryKey(s));
    if (stored == null) return null;
    final at = DateTime.fromMillisecondsSinceEpoch(stored);
    return at.isAfter(DateTime.now()) ? at : null;
  }

  /// Attempts survive a restart, so relaunching does not skip the wait.
  void _storeAttempts(int failures, DateTime? retryAt) {
    _services.preferences.setInt(_failuresKey(_services), failures);
    retryAt == null
        ? _services.preferences.remove(_retryKey(_services))
        : _services.preferences.setInt(
            _retryKey(_services),
            retryAt.millisecondsSinceEpoch,
          );
  }

  void setPin(String pin) {
    _services.preferences.setString(_key(_services), pin);
    emit(const VaultLockState(hasPin: true, isLocked: false));
  }

  void removePin() {
    _services.preferences.remove(_key(_services));
    emit(const VaultLockState(hasPin: false, isLocked: false));
  }

  void lock() {
    if (!state.hasPin || state.isLocked) return;
    emit(const VaultLockState(hasPin: true, isLocked: true));
  }

  void unlock(String pin) {
    final now = DateTime.now();
    if (state.retryAt?.isAfter(now) ?? false) return;
    if (_services.preferences.getString(_key(_services)) == pin) {
      _storeAttempts(0, null);
      emit(const VaultLockState(hasPin: true, isLocked: false));
      return;
    }
    final failures = state.failures + 1;
    final isBlocked = failures >= _maxFailures;
    final next = VaultLockState(
      hasPin: true,
      isLocked: true,
      failures: isBlocked ? 0 : failures,
      retryAt: isBlocked ? now.add(_penalty) : null,
    );
    _storeAttempts(next.failures, next.retryAt);
    emit(next);
  }
}
