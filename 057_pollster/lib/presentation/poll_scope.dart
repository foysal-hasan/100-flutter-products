import 'package:pollster/core/core.dart';

import '../domain/people.dart';
import '../domain/poll.dart';
import '../domain/poll_view.dart';
import 'cubits/settings_cubit.dart';

/// Builds [PollView] snapshots from the loaded collections.
extension PollScope on BuildContext {
  /// Rebuilds the caller whenever any collection changes.
  PollView watchPolls() =>
      _view(<T extends Entity>() => watch<CollectionCubit<T>>().items);

  PollView readPolls() =>
      _view(<T extends Entity>() => read<CollectionCubit<T>>().items);

  PollView _view(List<T> Function<T extends Entity>() items) => PollView(
    meId: meId,
    polls: items<Poll>(),
    comments: items<PollComment>(),
    members: items<Member>(),
    bonds: items<Bond>(),
    reports: items<Report>(),
  );

  String get meId => read<AccountCubit>().state.user?.id ?? '';
  String get myName => read<AccountCubit>().state.user?.name ?? 'You';

  String nameOf(PollView view, String userId) => userId == view.meId
      ? myName
      : view.member(userId)?.name ?? 'Former member';

  /// Unread news that deserves a badge.
  int watchUnread() {
    final read = select((SettingsCubit c) => c.state.readNews);
    final now = DateTime.now();
    return buildNews(
      watchPolls(),
      now,
    ).where((n) => n.isPending(read, now)).length;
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
