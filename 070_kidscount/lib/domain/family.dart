import 'family_settings.dart';
import 'level.dart';
import 'player.dart';
import 'session.dart';
import 'skill.dart';
import 'sticker.dart';

/// Read-only snapshot of the family and the child who is playing.
class Family {
  Family({
    required this.now,
    required this.settings,
    this.players = const [],
    List<Level> levels = const [],
    this.sessions = const [],
    this.stickers = const [],
  }) : levels = [...levels]..sort((a, b) => a.number.compareTo(b.number));

  final DateTime now;
  final FamilySettings settings;
  final List<Player> players;
  final List<Level> levels;

  /// All games of all children.
  final List<Session> sessions;
  final List<OwnedSticker> stickers;

  /// The chosen child; null when none is chosen or it was removed.
  Player? get player =>
      players.where((p) => p.id == settings.playerId).firstOrNull;

  /// Games of [playerId], newest first.
  List<Session> gamesOf(String playerId) =>
      sessions.where((s) => s.playerId == playerId).toList()
        ..sort((a, b) => b.playedAt.compareTo(a.playedAt));

  late final List<Session> games = player == null
      ? const []
      : gamesOf(player!.id);

  late final Map<String, int> best = bestStars(games);

  List<OwnedSticker> get myStickers =>
      stickers.where((s) => s.playerId == player?.id).toList();

  int starsOf(String playerId) => starsLeft(
    totalStars(gamesOf(playerId)),
    stickers.where((s) => s.playerId == playerId),
  );

  int get stars => player == null ? 0 : starsOf(player!.id);

  Level? get level => currentLevel(levels, best);

  int playedToday(String playerId) => weekOfPlay(gamesOf(playerId), now).last;

  /// Seconds the current child may still play; null without a limit.
  int? get secondsLeft => player == null
      ? null
      : settings.secondsLeft(playedToday(player!.id), now);

  bool get isBreakTime => secondsLeft == 0;

  Mastery mastery(String playerId, Skill skill) =>
      masteryOf(gamesOf(playerId).where((s) => s.skill == skill));

  /// Skill that most needs practice, or null when nothing does.
  Skill? weakestSkill(String playerId) {
    final games = gamesOf(playerId);
    Skill? weakest;
    var lowest = 0.85;
    for (final skill in Skill.values) {
      final recent = games.where((s) => s.skill == skill).take(5).toList();
      if (recent.isEmpty) continue;
      final rate = accuracy(recent);
      if (rate < lowest) {
        lowest = rate;
        weakest = skill;
      }
    }
    return weakest;
  }
}
