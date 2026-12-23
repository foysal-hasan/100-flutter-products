import 'package:mindbranch/core/core.dart';

import '../../domain/edit_history.dart';
import '../../domain/map_layout.dart';
import '../../domain/mind_map.dart';

/// Saves map edits and keeps undo history per map for this session. Every
/// screen that edits a map goes through here, so undo spans all of them.
class HistoryCubit extends Cubit<Map<String, EditHistory>> {
  HistoryCubit(this._maps) : super(const {});

  final CollectionCubit<MindMap> _maps;

  EditHistory of(String mapId) => state[mapId] ?? const EditHistory();

  /// Replaces the stored map with [next]. [tidy] rearranges it first.
  void commit(MindMap next, {bool tidy = false}) {
    final current = _maps.byId(next.id);
    if (current == null || current == next) return;
    _store(next.id, of(next.id).record(current));
    _maps.update(
      (tidy ? arrange(next) : next).copyWith(updatedAt: DateTime.now()),
    );
  }

  void undo(String mapId) {
    if (of(mapId).canUndo) _travel(mapId, of(mapId).undo);
  }

  void redo(String mapId) {
    if (of(mapId).canRedo) _travel(mapId, of(mapId).redo);
  }

  void _travel(String id, (MindMap, EditHistory) Function(MindMap) step) {
    final current = _maps.byId(id);
    if (current == null) return;
    final (map, history) = step(current);
    _store(id, history);
    _maps.update(map);
  }

  void _store(String id, EditHistory history) => emit({...state, id: history});
}
