import 'package:scanvault/core/core.dart';

import '../../domain/pin.dart';

/// Vault lock. The PIN digest is persisted; an open vault is not, so it is
/// always closed after a restart.
class LockCubit extends Cubit<PinLock> {
  LockCubit(this._services)
    : super(PinLock(digest: _services.preferences.getInt(_key(_services))));

  final AppServices _services;

  static String _key(AppServices services) => '${services.namespace}.pin';

  void choose(String pin) {
    emit(state.choose(pin, DateTime.now()));
    _services.preferences.setInt(_key(_services), state.digest!);
  }

  void attempt(String pin) => emit(state.attempt(pin, DateTime.now()));

  void lock() => emit(state.close());
}
