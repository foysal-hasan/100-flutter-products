import 'package:codekata/core/core.dart';

/// Persisted product preferences.
class DojoSettings extends Equatable {
  const DojoSettings({
    this.dailyGoal = 10,
    this.fontSize = 14,
    this.autoIndent = true,
    this.sprintSeconds = 60,
    this.tracks = const {},
  });

  /// Quiz answers per day.
  final int dailyGoal;
  final int fontSize;
  final bool autoIndent;
  final int sprintSeconds;

  /// Tracks used in mixed practice; empty means all of them.
  final Set<String> tracks;

  bool uses(String track) => tracks.isEmpty || tracks.contains(track);

  DojoSettings copyWith({
    int? dailyGoal,
    int? fontSize,
    bool? autoIndent,
    int? sprintSeconds,
    Set<String>? tracks,
  }) => DojoSettings(
    dailyGoal: dailyGoal ?? this.dailyGoal,
    fontSize: fontSize ?? this.fontSize,
    autoIndent: autoIndent ?? this.autoIndent,
    sprintSeconds: sprintSeconds ?? this.sprintSeconds,
    tracks: tracks ?? this.tracks,
  );

  @override
  List<Object?> get props => [
    dailyGoal,
    fontSize,
    autoIndent,
    sprintSeconds,
    tracks,
  ];
}
