import 'dart:convert';

import 'package:forumly/core/core.dart';

import '../../domain/feed.dart';

class ForumSettings extends Equatable {
  const ForumSettings({
    this.defaultSort = ThreadSort.hot,
    this.replySort = ReplySort.best,
    this.compact = false,
    this.confirmBeforeLeaving = true,
    this.inboxPosts = true,
    this.readInbox = const {},
    this.recentSearches = const [],
  });

  factory ForumSettings.fromJson(Json j) => ForumSettings(
    defaultSort:
        ThreadSort.values.asNameMap()[j['defaultSort']] ?? ThreadSort.hot,
    replySort: ReplySort.values.asNameMap()[j['replySort']] ?? ReplySort.best,
    compact: j['compact'] as bool? ?? false,
    confirmBeforeLeaving: j['confirmBeforeLeaving'] as bool? ?? true,
    inboxPosts: j['inboxPosts'] as bool? ?? true,
    readInbox: {...(j['readInbox'] as List<dynamic>? ?? []).cast<String>()},
    recentSearches: [
      ...(j['recentSearches'] as List<dynamic>? ?? []).cast<String>(),
    ],
  );

  final ThreadSort defaultSort;
  final ReplySort replySort;

  /// Hides thread previews in feeds.
  final bool compact;
  final bool confirmBeforeLeaving;

  /// Lists new threads by followed members in the inbox.
  final bool inboxPosts;
  final Set<String> readInbox;
  final List<String> recentSearches;

  Json toJson() => {
    'defaultSort': defaultSort.name,
    'replySort': replySort.name,
    'compact': compact,
    'confirmBeforeLeaving': confirmBeforeLeaving,
    'inboxPosts': inboxPosts,
    'readInbox': readInbox.toList(),
    'recentSearches': recentSearches,
  };

  ForumSettings copyWith({
    ThreadSort? defaultSort,
    ReplySort? replySort,
    bool? compact,
    bool? confirmBeforeLeaving,
    bool? inboxPosts,
    Set<String>? readInbox,
    List<String>? recentSearches,
  }) => ForumSettings(
    defaultSort: defaultSort ?? this.defaultSort,
    replySort: replySort ?? this.replySort,
    compact: compact ?? this.compact,
    confirmBeforeLeaving: confirmBeforeLeaving ?? this.confirmBeforeLeaving,
    inboxPosts: inboxPosts ?? this.inboxPosts,
    readInbox: readInbox ?? this.readInbox,
    recentSearches: recentSearches ?? this.recentSearches,
  );

  @override
  List<Object?> get props => [
    defaultSort,
    replySort,
    compact,
    confirmBeforeLeaving,
    inboxPosts,
    readInbox,
    recentSearches,
  ];
}

/// Product preferences, stored on the device.
class SettingsCubit extends Cubit<ForumSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.settings';

  static ForumSettings _restore(AppServices s) {
    final stored = s.preferences.getString(_key(s));
    return stored == null
        ? const ForumSettings()
        : ForumSettings.fromJson(jsonDecode(stored) as Json);
  }

  void save(ForumSettings next) {
    _services.preferences.setString(_key(_services), jsonEncode(next.toJson()));
    emit(next);
  }

  void markRead(Iterable<String> ids) =>
      save(state.copyWith(readInbox: {...state.readInbox, ...ids}));

  void markUnread(String id) =>
      save(state.copyWith(readInbox: {...state.readInbox}..remove(id)));

  void rememberSearch(String text) {
    final query = text.trim();
    if (query.length < 2) return;
    save(
      state.copyWith(
        recentSearches: [
          query,
          ...state.recentSearches.where(
            (s) => s.toLowerCase() != query.toLowerCase(),
          ),
        ].take(6).toList(),
      ),
    );
  }

  void clearSearches() => save(state.copyWith(recentSearches: const []));
}
