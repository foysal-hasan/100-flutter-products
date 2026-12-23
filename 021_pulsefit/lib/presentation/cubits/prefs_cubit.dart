import 'package:pulsefit/core/core.dart';

import '../../data/local_store.dart';
import '../../domain/session_draft.dart';
import '../../domain/user_prefs.dart';

class PrefsCubit extends Cubit<UserPrefs> {
  PrefsCubit(this._store) : super(_store.readPrefs());

  final LocalStore _store;

  void save(UserPrefs prefs) {
    emit(prefs);
    _store.writePrefs(prefs);
  }

  void markInboxSeen() => save(state.copyWith(inboxSeen: DateTime.now()));
}

/// The workout in progress, restored after the app was closed.
class DraftCubit extends Cubit<SessionDraft?> {
  DraftCubit(this._store) : super(_store.readDraft());

  final LocalStore _store;

  void save(SessionDraft draft) {
    if (isClosed) return;
    emit(draft);
    _store.writeDraft(draft);
  }

  void clear() {
    if (isClosed) return;
    emit(null);
    _store.writeDraft(null);
  }
}
