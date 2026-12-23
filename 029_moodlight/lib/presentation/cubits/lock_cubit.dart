import 'package:moodlight/core/core.dart';

class PinLockState extends Equatable {
  const PinLockState({required this.hasPin, required this.isLocked});

  final bool hasPin;
  final bool isLocked;

  @override
  List<Object?> get props => [hasPin, isLocked];
}

/// Four-digit lock in front of the journal. It keeps curious eyes out; it does
/// not encrypt anything.
class LockCubit extends Cubit<PinLockState> {
  LockCubit(this._services)
    : super(
        PinLockState(
          hasPin: _services.preferences.containsKey(_key(_services)),
          isLocked: _services.preferences.containsKey(_key(_services)),
        ),
      );

  static const pinLength = 4;

  final AppServices _services;

  static String _key(AppServices services) => '${services.namespace}.pin';

  /// Returns false when [pin] is wrong.
  bool unlock(String pin) {
    if (_services.preferences.getString(_key(_services)) != pin) return false;
    emit(const PinLockState(hasPin: true, isLocked: false));
    return true;
  }

  void lock() {
    if (state.hasPin) emit(const PinLockState(hasPin: true, isLocked: true));
  }

  Future<void> setPin(String pin) async {
    await _services.preferences.setString(_key(_services), pin);
    emit(const PinLockState(hasPin: true, isLocked: false));
  }

  Future<void> removePin() async {
    await _services.preferences.remove(_key(_services));
    emit(const PinLockState(hasPin: false, isLocked: false));
  }
}
