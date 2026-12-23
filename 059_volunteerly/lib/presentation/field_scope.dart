import 'package:volunteerly/core/core.dart';

import '../domain/commitment.dart';
import '../domain/field.dart';
import '../domain/matching.dart';
import '../domain/opportunity.dart';
import '../domain/people.dart';
import 'cubits/settings_cubit.dart';

export '../domain/commitment.dart' show hoursText;

/// Builds [Field] snapshots from the loaded collections.
extension FieldScope on BuildContext {
  /// Rebuilds the caller whenever any collection changes.
  Field watchField() =>
      _field(<T extends Entity>() => watch<CollectionCubit<T>>().items);

  Field readField() =>
      _field(<T extends Entity>() => read<CollectionCubit<T>>().items);

  Field _field(List<T> Function<T extends Entity>() items) => Field(
    meId: meId,
    organisations: items<Organisation>(),
    opportunities: items<Opportunity>(),
    commitments: items<Commitment>(),
    members: items<Member>(),
    crews: items<Crew>(),
    updates: items<CrewUpdate>(),
    signups: items<Signup>(),
    bonds: items<Bond>(),
    reports: items<Report>(),
    profile: items<VolunteerProfile>().firstOrNull ?? const VolunteerProfile(),
  );

  String get meId => read<AccountCubit>().state.user?.id ?? '';
  String get myName => read<AccountCubit>().state.user?.name ?? 'You';

  String nameOf(Field field, String userId) => userId == field.meId
      ? myName
      : field.member(userId)?.name ?? 'Former member';

  List<Notice> watchNotices() {
    final crewNews = select((SettingsCubit c) => c.state.crewNews);
    return buildNotices(
      watchField(),
      DateTime.now(),
    ).where((n) => crewNews || n.kind != NoticeKind.crewUpdate).toList();
  }

  /// Open tasks plus unread news of the last days.
  int watchPending() {
    final read = select((SettingsCubit c) => c.state.readNotices);
    final now = DateTime.now();
    return watchNotices()
        .where(
          (n) =>
              n.kind.isTask ||
              (n.kind != NoticeKind.crewUpdate &&
                  !read.contains(n.id) &&
                  now.difference(n.at).inDays < 4),
        )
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
