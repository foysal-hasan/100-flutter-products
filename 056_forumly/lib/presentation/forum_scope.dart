import 'package:forumly/core/core.dart';

import '../domain/forum.dart';
import '../domain/forum_view.dart';
import '../domain/inbox.dart';
import '../domain/moderation.dart';
import '../domain/people.dart';
import 'cubits/settings_cubit.dart';

/// Builds [ForumView] snapshots from the loaded collections.
extension ForumScope on BuildContext {
  /// Rebuilds the caller whenever any forum collection changes.
  ForumView watchForum() => _view(<T extends Entity>() => _watch<T>());

  ForumView readForum() =>
      _view(<T extends Entity>() => read<CollectionCubit<T>>().items);

  List<T> _watch<T extends Entity>() => watch<CollectionCubit<T>>().items;

  ForumView _view(List<T> Function<T extends Entity>() items) => ForumView(
    meId: meId,
    communities: items<Community>(),
    threads: items<ForumThread>(),
    replies: items<Reply>(),
    members: items<Member>(),
    bonds: items<Bond>(),
    reports: items<Report>(),
  );

  String get meId => read<AccountCubit>().state.user?.id ?? '';
  String get myName => read<AccountCubit>().state.user?.name ?? 'You';

  /// The signed-in user goes by their account name, everyone else by theirs.
  String nameOf(ForumView forum, String userId) => userId == forum.meId
      ? myName
      : forum.member(userId)?.name ?? 'Former member';

  List<InboxItem> watchInbox() {
    final showPosts = select((SettingsCubit c) => c.state.inboxPosts);
    return buildInbox(
      watchForum(),
      myHandle: handleFor(myName),
    ).where((i) => showPosts || i.kind != InboxKind.followedPost).toList();
  }

  int watchUnread() {
    final read = select((SettingsCubit c) => c.state.readInbox);
    final now = DateTime.now();
    return watchInbox().where((i) => i.isPending(read, now)).length;
  }
}

/// Snack bar with an undo action that closes by itself.
void showUndo(
  ScaffoldMessengerState messenger,
  String message,
  VoidCallback onUndo,
) => messenger
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(message),
      persist: false,
      duration: const Duration(seconds: 5),
      action: SnackBarAction(label: 'Undo', onPressed: onUndo),
    ),
  );
