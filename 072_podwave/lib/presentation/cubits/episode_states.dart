import 'package:podwave/core/core.dart';

import '../../domain/listening.dart';

extension EpisodeStates on CollectionCubit<EpisodeState> {
  EpisodeState of(String episodeId) =>
      byId(episodeId) ?? EpisodeState(id: episodeId);

  /// Applies [edit], creating the record on first use.
  void change(String episodeId, EpisodeState Function(EpisodeState) edit) {
    final next = edit(of(episodeId));
    byId(episodeId) == null ? add(next) : update(next);
  }
}

extension Readiness<T extends Entity> on CollectionCubit<T> {
  /// Completes with the items once loading finished, or empty when closed.
  Future<List<T>> get loaded async {
    if (state.status != LoadStatus.loading) return items;
    final done = await stream.firstWhere(
      (s) => s.status != LoadStatus.loading,
      orElse: CollectionState<T>.new,
    );
    return done.items;
  }
}
