import 'package:bookclub/core/core.dart';

import '../domain/book.dart';
import '../domain/club.dart';
import '../domain/meeting.dart';
import '../domain/people.dart';
import '../domain/reading_room.dart';
import 'cubits/settings_cubit.dart';

/// Builds [ReadingRoom] snapshots from the loaded collections.
extension RoomScope on BuildContext {
  /// Rebuilds the caller whenever any collection changes.
  ReadingRoom watchRoom() =>
      _room(<T extends Entity>() => watch<CollectionCubit<T>>().items);

  ReadingRoom readRoom() =>
      _room(<T extends Entity>() => read<CollectionCubit<T>>().items);

  ReadingRoom _room(List<T> Function<T extends Entity>() items) => ReadingRoom(
    meId: meId,
    books: items<Book>(),
    shelf: items<ShelfEntry>(),
    sessions: items<ReadingSession>(),
    notes: items<Note>(),
    clubs: items<Club>(),
    posts: items<ClubPost>(),
    nominations: items<Nomination>(),
    meetings: items<Meeting>(),
    members: items<Member>(),
    bonds: items<Bond>(),
    reports: items<Report>(),
  );

  String get meId => read<AccountCubit>().state.user?.id ?? '';
  String get myName => read<AccountCubit>().state.user?.name ?? 'You';

  String nameOf(ReadingRoom room, String userId) => userId == room.meId
      ? myName
      : room.member(userId)?.name ?? 'Former member';

  List<NewsItem> watchNews() {
    final nudges = select((SettingsCubit c) => c.state.planNudges);
    return buildNews(
      watchRoom(),
      DateTime.now(),
    ).where((n) => nudges || n.kind != NewsKind.behind).toList();
  }

  int watchUnread() {
    final read = select((SettingsCubit c) => c.state.readNews);
    final now = DateTime.now();
    return watchNews()
        .where((n) => !read.contains(n.id) && now.difference(n.at).inDays < 7)
        .length;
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
