import 'package:radiogarden/core/core.dart';

import '../../domain/airwaves.dart';
import 'radio_prefs.dart';
import 'tuner_cubit.dart';

extension AirContext on BuildContext {
  /// Rebuilds the caller whenever any joined collection changes.
  Airwaves watchAir() => Airwaves(
    stations: watch<CollectionCubit<Station>>().items,
    cities: watch<CollectionCubit<City>>().items,
    programs: watch<CollectionCubit<Program>>().items,
    follows: watch<CollectionCubit<Follow>>().items,
    recordings: watch<CollectionCubit<Recording>>().items,
    songs: watch<CollectionCubit<SavedSong>>().items,
    tracks: watch<CollectionCubit<Track>>().items,
    sessions: watch<CollectionCubit<Session>>().items,
  );

  void playStation(Station station) => read<TunerCubit>().play(station);

  void togglePreset(Station station) {
    final cubit = read<CollectionCubit<Station>>();
    final changes = Presets.toggle(cubit.items, station);
    if (changes.isEmpty) {
      toast('All ${Presets.limit} presets are in use. Remove one first.');
      return;
    }
    changes.forEach(cubit.update);
    toast(
      station.isPreset
          ? '${station.name} removed from presets'
          : 'Saved as preset ${changes.first.presetSlot! + 1}',
    );
  }

  void toggleFollow(Program program) {
    final follows = read<CollectionCubit<Follow>>();
    if (follows.byId(program.id) == null) {
      follows.add(Follow(id: program.id));
      toast('You will see ${program.title} in your inbox before it starts');
    } else {
      follows.remove(program.id);
    }
  }

  void toggleSong(Track track, Station station) {
    final songs = read<CollectionCubit<SavedSong>>();
    final saved = songs.byId(track.id);
    if (saved == null) {
      songs.add(
        SavedSong(track: track, stationId: station.id, savedAt: DateTime.now()),
      );
      toast('Saved to your songs');
    } else {
      songs.remove(track.id);
      undoable('Removed from your songs', () => songs.add(saved));
    }
  }

  /// Schedules one episode, or explains why it cannot be recorded.
  void recordEpisode(Program program, DateTime at) {
    final prefs = read<RadioPrefsCubit>().state;
    final recordings = read<CollectionCubit<Recording>>();
    final request = Recording(
      id: newId(),
      stationId: program.stationId,
      programId: program.id,
      title: program.title,
      startsAt: at,
      durationMinutes: program.durationMinutes,
      kbps: prefs.kbps,
    );
    final problem = recordingProblem(
      request,
      recordings.items,
      now: DateTime.now(),
      limitMegabytes: prefs.storageMegabytes,
    );
    if (problem != null) {
      toast(problem);
      return;
    }
    recordings.add(request);
    undoable(
      'Recording ${program.title}, ${Fmt.weekday(at)}',
      () => recordings.remove(request.id),
    );
  }

  /// Snack bar with an Undo action.
  void undoable(String message, VoidCallback undo) => ScaffoldMessenger.of(this)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        persist: false,
        duration: const Duration(seconds: 5),
        action: SnackBarAction(label: 'Undo', onPressed: undo),
      ),
    );
}
