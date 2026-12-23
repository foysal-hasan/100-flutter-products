import 'package:mindbranch/core/core.dart';

import '../domain/library.dart';
import '../domain/mind_map.dart';
import 'cubits/history_cubit.dart';

const markerIcons = {
  Marker.star: Icons.star_rounded,
  Marker.question: Icons.help_rounded,
  Marker.risk: Icons.warning_rounded,
  Marker.idea: Icons.lightbulb_rounded,
  Marker.money: Icons.payments_rounded,
  Marker.people: Icons.group_rounded,
  Marker.place: Icons.place_rounded,
  Marker.time: Icons.schedule_rounded,
};

extension MapContext on BuildContext {
  CollectionCubit<MindMap> get mapsCubit => read<CollectionCubit<MindMap>>();
  HistoryCubit get history => read<HistoryCubit>();

  List<MindMap> watchMaps() => watch<CollectionCubit<MindMap>>().state.items;

  MindMap? watchMap(String id) => watch<CollectionCubit<MindMap>>().byId(id);

  void undoable(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );

  /// Moves [map] to the trash, with undo.
  void trash(MindMap map) {
    final cubit = mapsCubit
      ..update(map.copyWith(favourite: false, deletedAt: DateTime.now));
    undoable('${map.title} moved to trash', () => cubit.update(map));
  }

  /// Checks or unchecks a task without affecting the undo history of others.
  void toggleTask(MindMap map, MindNode node) => history.commit(
    map.replaceNode(
      node.copyWith(status: node.isDone ? TaskStatus.open : TaskStatus.done),
    ),
  );
}

String countLabel(int count, String one, [String? many]) =>
    '$count ${count == 1 ? one : many ?? '${one}s'}';

String dueLabel(DateTime due) =>
    switch (due.dateOnly.difference(DateTime.now().dateOnly).inHours / 24) {
      final d when d.round() == 0 => 'Today',
      final d when d.round() == 1 => 'Tomorrow',
      final d when d.round() == -1 => 'Yesterday',
      _ => Fmt.weekday(due),
    };

/// Folder with [id], or null for maps outside any folder.
MapFolder? watchFolder(BuildContext context, String id) =>
    context.watch<CollectionCubit<MapFolder>>().byId(id);
