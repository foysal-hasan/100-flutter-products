import 'package:newswire/core/core.dart';

import '../domain/alerts.dart';
import '../domain/article.dart';
import '../domain/comment.dart';
import '../domain/follow.dart';
import '../domain/live_story.dart';
import '../domain/reading.dart';
import 'cubits/preferences_cubit.dart';

/// Shorthand for the reader's data. The getters subscribe, so call them from
/// `build`; the methods are for callbacks.
extension ReaderContext on BuildContext {
  List<T> all<T extends Entity>() => watch<CollectionCubit<T>>().items;

  CollectionCubit<T> store<T extends Entity>() => read<CollectionCubit<T>>();

  Interests get interests => Interests(all<Follow>());

  ReadingLog get readingLog => ReadingLog(all<Reading>(), all<Article>());

  ReaderPreferences get prefs => watch<PreferencesCubit>().state;

  List<NewsAlert> get alerts => buildAlerts(
    articles: all<Article>(),
    live: all<LiveStory>(),
    comments: all<Comment>(),
    keywords: all<KeywordAlert>(),
    interests: interests,
    enabled: prefs.alerts,
    userId: watch<AccountCubit>().state.user?.id,
    now: DateTime.now(),
  );

  void toggleFollow(FollowKind kind, String key) {
    final cubit = store<Follow>();
    final follow = Follow(kind, key);
    if (cubit.byId(follow.id) != null) {
      cubit.remove(follow.id);
      return;
    }
    // Following and muting the same topic would contradict each other.
    final opposite = switch (kind) {
      FollowKind.topic => Follow(FollowKind.muted, key),
      FollowKind.muted => Follow(FollowKind.topic, key),
      _ => null,
    };
    if (opposite != null && cubit.byId(opposite.id) != null) {
      cubit.remove(opposite.id);
    }
    cubit.add(follow);
  }

  void recordProgress(String articleId, double progress) {
    final cubit = store<Reading>();
    final reading = Reading.today(articleId, progress);
    final existing = cubit.byId(reading.id);
    if (existing == null) {
      cubit.add(reading);
    } else if (existing.progress < progress) {
      cubit.update(reading);
    }
  }

  /// Removes an item and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = store<T>()..remove(item.id);
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.add(item),
          ),
        ),
      );
  }
}
