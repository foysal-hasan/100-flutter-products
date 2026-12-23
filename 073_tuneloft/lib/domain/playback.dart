import 'dart:math';

import 'package:tuneloft/core/core.dart';

import 'music.dart';

enum QueueRepeat { off, all, one }

/// The queue and the position in it.
class Playback extends Equatable {
  const Playback({
    this.queue = const [],
    this.index = 0,
    this.position = Duration.zero,
    this.isPlaying = false,
    this.repeat = QueueRepeat.off,
    this.source = '',
    this.original,
    this.crossfade = Duration.zero,
    this.sleepLeft,
  });

  final List<Track> queue;
  final int index;
  final Duration position;
  final bool isPlaying;
  final QueueRepeat repeat;

  /// Where the queue came from, for example an album title.
  final String source;

  /// Order before shuffling, or null when not shuffled.
  final List<Track>? original;

  /// How early the next song starts.
  final Duration crossfade;

  /// Time until playback pauses, or null without a timer.
  final Duration? sleepLeft;

  bool get isShuffled => original != null;

  Track? get current => index < queue.length ? queue[index] : null;

  List<Track> get upNext => queue.skip(index + 1).toList();

  double get progress {
    final total = current?.duration.inMilliseconds ?? 0;
    return total == 0 ? 0 : (position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  Playback advance(Duration elapsed) {
    final track = current;
    if (track == null || !isPlaying) return this;
    final left = sleepLeft == null ? null : sleepLeft! - elapsed;
    if (left != null && left <= Duration.zero) {
      return copyWith(isPlaying: false, sleepLeft: () => null);
    }
    final ticked = copyWith(sleepLeft: () => left);
    final next = position + elapsed;
    final hasNext = index + 1 < queue.length && repeat != QueueRepeat.one;
    final end = track.duration - (hasNext ? crossfade : Duration.zero);
    if (next < end) return ticked.copyWith(position: next);
    return repeat == QueueRepeat.one
        ? ticked.copyWith(position: Duration.zero)
        : ticked.skipNext();
  }

  /// Next track; wraps when repeating, otherwise stops after the last one.
  /// Skipping by hand leaves a repeated song.
  Playback skipNext() {
    if (index + 1 < queue.length) {
      return copyWith(index: index + 1, position: Duration.zero);
    }
    return copyWith(
      index: 0,
      position: Duration.zero,
      isPlaying: repeat != QueueRepeat.off && isPlaying,
    );
  }

  /// Restarts the track when past three seconds, otherwise goes back one.
  Playback skipPrevious() => copyWith(
    index: position > const Duration(seconds: 3) || index == 0
        ? index
        : index - 1,
    position: Duration.zero,
  );

  /// Shuffles everything after the current song, or restores the order.
  Playback toggleShuffle(Random random) {
    final playing = current;
    if (playing == null) return this;
    final before = original;
    if (before != null) {
      final at = before.indexOf(playing);
      return copyWith(
        queue: before,
        index: at < 0 ? 0 : at,
        original: () => null,
      );
    }
    final rest = [...queue]..removeAt(index);
    return copyWith(
      queue: [playing, ...rest..shuffle(random)],
      index: 0,
      original: () => queue,
    );
  }

  Playback enqueue(List<Track> tracks, {bool next = false}) => copyWith(
    queue: next
        ? [...queue.take(index + 1), ...tracks, ...queue.skip(index + 1)]
        : [...queue, ...tracks],
    original: () => original == null ? null : [...original!, ...tracks],
  );

  /// Removes a queued song. The current one cannot be removed.
  Playback removeAt(int i) {
    if (i == index || i < 0 || i >= queue.length) return this;
    final removed = queue[i];
    return copyWith(
      queue: [...queue]..removeAt(i),
      index: i < index ? index - 1 : index,
      original: () =>
          original == null ? null : ([...original!]..remove(removed)),
    );
  }

  /// Moves a song within the part of the queue that is still to come.
  Playback moveUpNext(int from, int to) {
    final next = upNext;
    final track = next.removeAt(from);
    next.insert(to.clamp(0, next.length), track);
    return copyWith(queue: [...queue.take(index + 1), ...next]);
  }

  Playback copyWith({
    List<Track>? queue,
    int? index,
    Duration? position,
    bool? isPlaying,
    QueueRepeat? repeat,
    List<Track>? Function()? original,
    Duration? crossfade,
    Duration? Function()? sleepLeft,
  }) => Playback(
    queue: queue ?? this.queue,
    index: index ?? this.index,
    position: position ?? this.position,
    isPlaying: isPlaying ?? this.isPlaying,
    repeat: repeat ?? this.repeat,
    source: source,
    original: original == null ? this.original : original(),
    crossfade: crossfade ?? this.crossfade,
    sleepLeft: sleepLeft == null ? this.sleepLeft : sleepLeft(),
  );

  @override
  List<Object?> get props => [
    queue,
    index,
    position,
    isPlaying,
    repeat,
    source,
    original,
    crossfade,
    sleepLeft,
  ];
}
