import 'package:podwave/core/core.dart';

import '../domain/library.dart';
import '../domain/listening.dart';
import '../domain/podcast.dart';
import 'cubits/download_cubit.dart';
import 'cubits/episode_states.dart';
import 'cubits/player_cubit.dart';
import 'cubits/preferences_cubit.dart';

/// Shorthand for the listener's data. The getters subscribe, so call them from
/// `build`; the methods are for callbacks.
extension ListenerContext on BuildContext {
  List<T> all<T extends Entity>() => watch<CollectionCubit<T>>().items;

  CollectionCubit<T> store<T extends Entity>() => read<CollectionCubit<T>>();

  PlayerCubit get player => read<PlayerCubit>();

  ListenerPreferences get prefs => watch<PreferencesCubit>().state;

  /// Current preferences without subscribing.
  ListenerPreferences get prefsNow => read<PreferencesCubit>().state;

  Library get library => Library(
    shows: all<Show>(),
    episodes: all<Episode>(),
    states: all<EpisodeState>(),
  );

  Show? showOf(Episode episode) =>
      watch<CollectionCubit<Show>>().byId(episode.showId);

  void changeEpisode(String id, EpisodeState Function(EpisodeState) edit) =>
      store<EpisodeState>().change(id, edit);

  void download(Episode episode) {
    final downloads = read<DownloadCubit>();
    final problem =
        Library(
          shows: const [],
          episodes: store<Episode>().items,
          states: store<EpisodeState>().items,
        ).downloadProblem(
          episode,
          prefsNow.storageLimit,
          pending: downloads.pendingMegabytes,
        );
    if (problem != null) {
      toast(problem);
    } else {
      downloads.start(episode);
      toast('Downloading "${episode.title}"');
    }
  }

  void undoable(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );

  /// Removes an item and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = store<T>()..remove(item.id);
    undoable(message, () => cubit.add(item));
  }
}

/// `1 h 05 min` or `42 min`.
String longDuration(Duration d) {
  final minutes = d.inMinutes % 60;
  if (d.inHours > 0 && minutes == 0) return '${d.inHours} h';
  return d.inHours == 0
      ? '${d.inMinutes} min'
      : '${d.inHours} h ${minutes.toString().padLeft(2, '0')} min';
}
