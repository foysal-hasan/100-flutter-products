import 'package:meetcircle/core/core.dart';

import '../../domain/circle.dart';
import '../../domain/meetup.dart';
import '../../domain/member.dart';
import '../../domain/place.dart';
import '../cubits/meet_settings_cubit.dart';
import '../safety/safety_cubit.dart';

typedef MembersCubit = CollectionCubit<Member>;
typedef CirclesCubit = CollectionCubit<Circle>;

extension MemberContext on BuildContext {
  Member? memberOf(String id) => read<MembersCubit>().byId(id);

  /// Display name; the signed-in user's comes from the account.
  String nameOf(String id) => id == me
      ? read<AccountCubit>().state.user?.name ?? 'You'
      : memberOf(id)?.name ?? 'Unknown';

  String shortNameOf(String id) =>
      id == me ? 'You' : nameOf(id).split(' ').first;

  /// Where distances are measured from.
  Area watchHome() =>
      select((MembersCubit c) => c.byId(me)?.area) ?? Area.oldTown;

  String distanceTo(Place place) => distanceLabel(
    place.distanceTo(watchHome()),
    isMetric: watch<MeetSettingsCubit>().state.isMetric,
  );

  /// Events by blocked hosts, and private circle events for outsiders.
  bool Function(Meetup) watchHidden() {
    final safety = watch<SafetyCubit>();
    final circles = watch<CirclesCubit>();
    return (event) {
      if (safety.isBlocked(event.hostId)) return true;
      final circle = event.circleId == null
          ? null
          : circles.byId(event.circleId!);
      return circle != null &&
          circle.isPrivate &&
          !circle.isMember &&
          event.mine == null;
    };
  }
}

/// `Today`, `Tomorrow`, `Sat, 26 Dec`.
String dayLabel(DateTime at) {
  final now = DateTime.now();
  if (at.isSameDay(now)) return 'Today';
  if (at.isSameDay(DateTime(now.year, now.month, now.day + 1))) {
    return 'Tomorrow';
  }
  return Fmt.weekday(at);
}

String timeRange(Meetup event) =>
    '${Fmt.time(event.startsAt)} to ${Fmt.time(event.endsAt)}';

String priceLabel(int cents) => cents == 0
    ? 'Free'
    : Fmt.money(cents / 100, decimals: cents % 100 == 0 ? 0 : 2);
