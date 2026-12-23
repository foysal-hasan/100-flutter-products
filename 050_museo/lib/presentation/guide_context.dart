import 'package:museo/core/core.dart';

import '../domain/building.dart';
import '../domain/museum.dart';
import '../domain/tour.dart';

/// Lookups and small use cases shared by most pages.
extension GuideContext on BuildContext {
  Building watchBuilding() => Building(watch<CollectionCubit<Room>>().items);

  String roomName(String id) =>
      read<CollectionCubit<Room>>().byId(id)?.name ?? 'Museum';

  Set<String> watchSeen() => {
    for (final s in watch<CollectionCubit<SeenWork>>().items) s.id,
  };

  List<Artwork> worksOf(Iterable<String> ids) {
    final all = read<CollectionCubit<Artwork>>();
    return [for (final id in ids) ?all.byId(id)];
  }

  void toggleSeen(Artwork work) {
    final seen = read<CollectionCubit<SeenWork>>();
    if (seen.byId(work.id) == null) {
      seen.add(SeenWork(id: work.id, date: DateTime.now()));
    } else {
      seen.remove(work.id);
    }
  }
}
