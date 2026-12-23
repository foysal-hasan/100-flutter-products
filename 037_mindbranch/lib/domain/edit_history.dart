import 'mind_map.dart';

/// Undo and redo stacks of one map.
class EditHistory {
  const EditHistory({this.past = const [], this.future = const []});

  static const limit = 50;

  final List<MindMap> past;
  final List<MindMap> future;

  bool get canUndo => past.isNotEmpty;
  bool get canRedo => future.isNotEmpty;

  /// Remembers [current] before it changes. Clears the redo stack.
  EditHistory record(MindMap current) {
    final next = [...past, current];
    return EditHistory(
      past: next.length > limit ? next.sublist(next.length - limit) : next,
    );
  }

  (MindMap, EditHistory) undo(MindMap current) => (
    past.last,
    EditHistory(
      past: past.sublist(0, past.length - 1),
      future: [...future, current],
    ),
  );

  (MindMap, EditHistory) redo(MindMap current) => (
    future.last,
    EditHistory(
      past: [...past, current],
      future: future.sublist(0, future.length - 1),
    ),
  );
}
