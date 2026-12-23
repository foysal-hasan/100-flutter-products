import 'package:amora/core/core.dart';

import '../../domain/own_profile.dart';
import '../../domain/profile.dart';
import '../cubits/amora_settings_cubit.dart';
import '../cubits/dates_cubit.dart';
import '../cubits/people_cubit.dart';
import '../safety/safety_actions.dart';
import '../safety/undo_toast.dart';

typedef OwnCubit = CollectionCubit<OwnProfile>;

extension AmoraContext on BuildContext {
  String get _ownId => read<AccountCubit>().state.user?.id ?? '';

  /// The user's profile. Pages below the age gate can rely on it.
  OwnProfile watchMe() {
    final id = _ownId;
    return select((OwnCubit c) => c.byId(id))!;
  }

  OwnProfile readMe() => read<OwnCubit>().byId(_ownId)!;

  String get myName => read<AccountCubit>().state.user?.name ?? 'You';

  String distanceOf(Profile profile) {
    final isMetric = watch<AmoraSettingsCubit>().state.isMetric;
    return isMetric
        ? '${profile.distanceKm} km away'
        : '${(profile.distanceKm / 1.609344).round()} mi away';
  }
}

/// Blocks someone and calls off any date. Returns whether it happened.
Future<bool> blockPerson(BuildContext context, Profile person) async {
  final dates = context.read<DatesCubit>();
  final done = await confirmBlock(context, person.id, person.firstName);
  if (done) dates.cancelAllWith(person.id);
  return done;
}

/// Ends a match after confirmation, with undo. Returns whether it happened.
Future<bool> unmatchPerson(BuildContext context, Profile person) async {
  final people = context.read<PeopleCubit>();
  final dates = context.read<DatesCubit>();
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await context.confirm(
    title: 'Unmatch ${person.firstName}?',
    message: 'Your chat closes for both of you and planned dates are off.',
    action: 'Unmatch',
  );
  if (!confirmed) return false;
  final plans = [
    for (final p in dates.items)
      if (p.profileId == person.id) p,
  ];
  dates.cancelAllWith(person.id);
  people.unmatch(person.id);
  showUndo(messenger, 'Unmatched ${person.firstName}', () {
    people.rematch(person.id);
    plans.forEach(dates.update);
  });
  return true;
}
