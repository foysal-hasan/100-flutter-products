import 'package:podwave/core/core.dart';

import 'podcast.dart';

/// Snapshot of what is playing and what comes next.
class Playback extends Equatable {
  const Playback({
    this.current,
    this.position = Duration.zero,
    this.isPlaying = false,
    this.speed = 1,
    this.queue = const [],
    this.outroSkip = Duration.zero,
    this.sleepLeft,
    this.sleepsAtEnd = false,
  });

  static const speeds = [0.8, 1.0, 1.25, 1.5, 2.0];

  final Episode? current;
  final Duration position;
  final bool isPlaying;
  final double speed;
  final List<Episode> queue;

  /// Trimmed from the end of [current].
  final Duration outroSkip;

  /// Listening time until playback pauses, or null without a timer.
  final Duration? sleepLeft;

  /// Pauses when the current episode ends.
  final bool sleepsAtEnd;

  bool get hasSleepTimer => sleepLeft != null || sleepsAtEnd;

  double get progress {
    final total = current?.duration.inMilliseconds ?? 0;
    return total == 0 ? 0 : (position.inMilliseconds / total).clamp(0.0, 1.0);
  }

  /// Wall-clock time left at the current speed.
  Duration get timeLeft => current == null
      ? Duration.zero
      : (current!.duration - position) * (1 / speed);

  /// Wall-clock time needed to finish the current episode and the queue.
  Duration get queueTime =>
      timeLeft +
      queue.fold(Duration.zero, (sum, e) => sum + e.duration) * (1 / speed);

  /// Moves playback on by [elapsed] of real time, rolling into the queue at the
  /// end. A sleep timer pauses instead.
  Playback advance(Duration elapsed) {
    final episode = current;
    if (episode == null || !isPlaying) return this;
    final left = sleepLeft == null ? null : sleepLeft! - elapsed;
    if (left != null && left <= Duration.zero) {
      return seek(
        position + sleepLeft! * speed,
      ).copyWith(isPlaying: false).withoutSleepTimer();
    }
    final next = position + elapsed * speed;
    if (next < episode.duration - outroSkip) {
      return copyWith(position: next, sleepLeft: left);
    }
    if (sleepsAtEnd) {
      return copyWith(
        position: episode.duration,
        isPlaying: false,
      ).withoutSleepTimer();
    }
    return copyWith(sleepLeft: left).skip();
  }

  /// Starts the next queued episode, or stops at the end when there is none.
  Playback skip() => queue.isEmpty
      ? copyWith(position: current?.duration ?? Duration.zero, isPlaying: false)
      : Playback(
          current: queue.first,
          isPlaying: true,
          speed: speed,
          queue: queue.sublist(1),
          sleepLeft: sleepLeft,
          sleepsAtEnd: sleepsAtEnd,
        );

  Playback seek(Duration target) {
    final total = current?.duration ?? Duration.zero;
    return copyWith(
      position: target < Duration.zero
          ? Duration.zero
          : target > total
          ? total
          : target,
    );
  }

  /// Moves to the start of the next ([by] = 1) or previous (-1) chapter. Going
  /// back within a chapter first returns to its own start.
  Playback jumpChapter(int by) {
    final chapters = current?.chapters ?? const <Chapter>[];
    if (chapters.isEmpty) return this;
    final index = current!.chapterAt(position);
    if (by < 0 &&
        index >= 0 &&
        position - chapters[index].start > const Duration(seconds: 3)) {
      return seek(chapters[index].start);
    }
    final target = index + by;
    if (target >= chapters.length) return this;
    return seek(target < 0 ? Duration.zero : chapters[target].start);
  }

  Playback withoutSleepTimer() => Playback(
    current: current,
    position: position,
    isPlaying: isPlaying,
    speed: speed,
    queue: queue,
    outroSkip: outroSkip,
  );

  Playback copyWith({
    Duration? position,
    bool? isPlaying,
    double? speed,
    List<Episode>? queue,
    Duration? outroSkip,
    Duration? sleepLeft,
    bool? sleepsAtEnd,
  }) => Playback(
    current: current,
    position: position ?? this.position,
    isPlaying: isPlaying ?? this.isPlaying,
    speed: speed ?? this.speed,
    queue: queue ?? this.queue,
    outroSkip: outroSkip ?? this.outroSkip,
    sleepLeft: sleepLeft ?? this.sleepLeft,
    sleepsAtEnd: sleepsAtEnd ?? this.sleepsAtEnd,
  );

  @override
  List<Object?> get props => [
    current,
    position,
    isPlaying,
    speed,
    queue,
    outroSkip,
    sleepLeft,
    sleepsAtEnd,
  ];
}
