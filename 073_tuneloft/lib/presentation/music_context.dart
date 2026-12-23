import 'package:tuneloft/core/core.dart';

import '../domain/listening.dart';
import '../domain/music.dart';
import 'cubits/player_cubit.dart';
import 'cubits/preferences_cubit.dart';

/// Shorthand for the listener's data. The getters subscribe, so call them from
/// `build`; the methods are for callbacks.
extension MusicContext on BuildContext {
  List<T> all<T extends Entity>() => watch<CollectionCubit<T>>().items;

  CollectionCubit<T> store<T extends Entity>() => read<CollectionCubit<T>>();

  PlayerCubit get player => read<PlayerCubit>();

  PlayerPreferences get prefs => watch<PreferencesCubit>().state;

  Replay replay([ReplayRange range = ReplayRange.all]) =>
      Replay(all<Play>(), all<Track>(), range: range);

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
}

/// `14 songs, 48 min`
String songCount(List<Track> tracks) =>
    '${tracks.length} ${tracks.length == 1 ? 'song' : 'songs'}, '
    '${longDuration(totalDuration(tracks))}';

/// `1 h 5 min` or `42 min`.
String longDuration(Duration d) => d.inHours == 0
    ? '${d.inMinutes} min'
    : '${d.inHours} h ${d.inMinutes % 60} min';
