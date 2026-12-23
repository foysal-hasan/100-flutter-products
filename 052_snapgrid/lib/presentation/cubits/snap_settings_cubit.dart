import 'package:snapgrid/core/core.dart';

import '../../domain/post.dart';

class SnapSettings extends Equatable {
  const SnapSettings({
    this.followedTags = const {},
    this.hiddenWords = '',
    this.audience = Audience.everyone,
    this.gridColumns = 3,
    this.showsLikeCounts = true,
    this.activitySeenAt,
  });

  final Set<String> followedTags;

  /// Comma-separated words; comments containing one are hidden.
  final String hiddenWords;

  /// Preselected audience of new posts and stories.
  final Audience audience;
  final int gridColumns;
  final bool showsLikeCounts;
  final DateTime? activitySeenAt;

  @override
  List<Object?> get props => [
    followedTags,
    hiddenWords,
    audience,
    gridColumns,
    showsLikeCounts,
    activitySeenAt,
  ];
}

/// Preferences stored on this device.
class SnapSettingsCubit extends Cubit<SnapSettings> {
  SnapSettingsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static SnapSettings _read(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    return SnapSettings(
      followedTags: {...?p.getStringList('$n.followedTags')},
      hiddenWords: p.getString('$n.hiddenWords') ?? 'follow for follow, promo',
      audience:
          Audience.values.asNameMap()[p.getString('$n.audience')] ??
          Audience.everyone,
      gridColumns: p.getInt('$n.gridColumns') ?? 3,
      showsLikeCounts: p.getBool('$n.showLikes') ?? true,
      activitySeenAt: DateTime.tryParse(p.getString('$n.activitySeen') ?? ''),
    );
  }

  void toggleTag(String tag) {
    final tags = {...state.followedTags};
    if (!tags.remove(tag)) tags.add(tag);
    _save(
      () => _services.preferences.setStringList(
        _key('followedTags'),
        tags.toList(),
      ),
    );
  }

  void setHiddenWords(String words) => _save(
    () => _services.preferences.setString(_key('hiddenWords'), words.trim()),
  );

  void setAudience(Audience audience) => _save(
    () => _services.preferences.setString(_key('audience'), audience.name),
  );

  void setGridColumns(int columns) =>
      _save(() => _services.preferences.setInt(_key('gridColumns'), columns));

  void setShowsLikeCounts({required bool on}) =>
      _save(() => _services.preferences.setBool(_key('showLikes'), on));

  void markActivitySeen() => _save(
    () => _services.preferences.setString(
      _key('activitySeen'),
      DateTime.now().toIso8601String(),
    ),
  );

  String _key(String name) => '${_services.namespace}.$name';

  /// Preferences update their in-memory copy synchronously.
  void _save(Future<bool> Function() write) {
    write();
    emit(_read(_services));
  }
}
