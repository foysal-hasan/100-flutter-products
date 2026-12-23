import 'package:daybook/core/core.dart';

import '../../data/repositories.dart';
import '../../domain/diary_entry.dart';

/// The unfinished new entry, offered again on the journal page.
class DraftCubit extends Cubit<DiaryEntry?> {
  DraftCubit(this._store) : super(_store.read());

  final DraftStore _store;

  void save(DiaryEntry draft) => _set(
    draft.title.trim().isEmpty && draft.body.trim().isEmpty ? null : draft,
  );

  void clear() => _set(null);

  void _set(DiaryEntry? draft) {
    _store.write(draft);
    emit(draft);
  }
}
