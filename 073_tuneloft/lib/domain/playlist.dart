import 'package:tuneloft/core/core.dart';

import 'music.dart';

enum TrackSort {
  custom('Custom order'),
  title('Title'),
  artist('Artist'),
  longest('Longest'),
  tempo('Tempo');

  const TrackSort(this.label);

  final String label;

  List<Track> apply(List<Track> tracks) => this == TrackSort.custom
      ? tracks
      : ([...tracks]..sort(
          (a, b) => switch (this) {
            TrackSort.custom => 0,
            TrackSort.title => a.title.compareTo(b.title),
            TrackSort.artist => a.artist.compareTo(b.artist),
            TrackSort.longest => b.duration.compareTo(a.duration),
            TrackSort.tempo => a.bpm.compareTo(b.bpm),
          },
        ));
}

class Playlist extends Entity {
  const Playlist({
    required this.id,
    required this.name,
    required this.trackIds,
    this.description = '',
  });

  @override
  final String id;
  final String name;
  final String description;
  final List<String> trackIds;

  /// Adds the track, or removes it when already present.
  Playlist toggled(String trackId) => copyWith(
    trackIds: trackIds.contains(trackId)
        ? trackIds.where((id) => id != trackId).toList()
        : [...trackIds, trackId],
  );

  Playlist moved(int from, int to) {
    final ids = [...trackIds];
    final id = ids.removeAt(from);
    return copyWith(trackIds: ids..insert(to.clamp(0, ids.length), id));
  }

  /// Appends the songs that are not in the list yet.
  Playlist withAll(Iterable<String> ids) =>
      copyWith(trackIds: {...trackIds, ...ids}.toList());

  List<Track> resolve(List<Track> library) {
    final byId = {for (final track in library) track.id: track};
    return [for (final id in trackIds) ?byId[id]];
  }

  Playlist copyWith({
    String? name,
    String? description,
    List<String>? trackIds,
  }) => Playlist(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    trackIds: trackIds ?? this.trackIds,
  );

  static String? validateName(
    String? value,
    List<Playlist> existing, {
    String? editingId,
  }) {
    final name = value?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return 'Enter a name';
    return existing.any(
          (p) => p.id != editingId && p.name.toLowerCase() == name,
        )
        ? 'You already have a playlist with this name'
        : null;
  }

  @override
  List<Object?> get props => [id, name, description, trackIds];
}
