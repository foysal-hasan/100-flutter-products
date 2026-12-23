import 'package:threadly/core/core.dart';

import '../../domain/note.dart';

enum HomeFeed {
  forYou('For you'),
  following('Following');

  const HomeFeed(this.label);

  final String label;
}

class ReadingPrefs extends Equatable {
  const ReadingPrefs({
    this.textScale = 1,
    this.opensOn = HomeFeed.forYou,
    this.replyRule = ReplyRule.everyone,
    this.coversWarnings = true,
    this.mutedWords = const [],
    this.recentSearches = const [],
    this.activitySeenAt,
  });

  /// Multiplies the size of note text.
  final double textScale;
  final HomeFeed opensOn;

  /// Preselected for new notes.
  final ReplyRule replyRule;
  final bool coversWarnings;
  final List<String> mutedWords;
  final List<String> recentSearches;
  final DateTime? activitySeenAt;

  @override
  List<Object?> get props => [
    textScale,
    opensOn,
    replyRule,
    coversWarnings,
    mutedWords,
    recentSearches,
    activitySeenAt,
  ];
}

/// Reading and writing preferences stored on this device.
class ReadingCubit extends Cubit<ReadingPrefs> {
  ReadingCubit(this._services) : super(_read(_services));

  static const maxRecentSearches = 8;

  final AppServices _services;

  static ReadingPrefs _read(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    return ReadingPrefs(
      textScale: p.getDouble('$n.textScale') ?? 1,
      opensOn:
          HomeFeed.values.asNameMap()[p.getString('$n.opensOn')] ??
          HomeFeed.forYou,
      replyRule:
          ReplyRule.values.asNameMap()[p.getString('$n.replyRule')] ??
          ReplyRule.everyone,
      coversWarnings: p.getBool('$n.coversWarnings') ?? true,
      mutedWords: p.getStringList('$n.mutedWords') ?? const ['playbook'],
      recentSearches: p.getStringList('$n.searches') ?? const [],
      activitySeenAt: DateTime.tryParse(p.getString('$n.activitySeen') ?? ''),
    );
  }

  void setTextScale(double value) =>
      _save(() => _services.preferences.setDouble(_key('textScale'), value));

  void setOpensOn(HomeFeed feed) =>
      _save(() => _services.preferences.setString(_key('opensOn'), feed.name));

  void setReplyRule(ReplyRule rule) => _save(
    () => _services.preferences.setString(_key('replyRule'), rule.name),
  );

  void setCoversWarnings({required bool on}) =>
      _save(() => _services.preferences.setBool(_key('coversWarnings'), on));

  /// Adds a word unless it is empty or already muted.
  bool addMutedWord(String word) {
    final value = word.trim().toLowerCase();
    if (value.isEmpty || state.mutedWords.contains(value)) return false;
    _saveWords([...state.mutedWords, value]);
    return true;
  }

  void removeMutedWord(String word) =>
      _saveWords(state.mutedWords.where((w) => w != word).toList());

  void rememberSearch(String query) {
    final value = query.trim();
    if (value.isEmpty) return;
    _saveSearches(
      [
        value,
        ...state.recentSearches.where((s) => s != value),
      ].take(maxRecentSearches).toList(),
    );
  }

  void clearSearches() => _saveSearches(const []);

  void markActivitySeen() => _save(
    () => _services.preferences.setString(
      _key('activitySeen'),
      DateTime.now().toIso8601String(),
    ),
  );

  void _saveWords(List<String> words) => _save(
    () => _services.preferences.setStringList(_key('mutedWords'), words),
  );

  void _saveSearches(List<String> searches) => _save(
    () => _services.preferences.setStringList(_key('searches'), searches),
  );

  String _key(String name) => '${_services.namespace}.$name';

  /// Preferences update their in-memory copy synchronously.
  void _save(Future<bool> Function() write) {
    write();
    emit(_read(_services));
  }
}
