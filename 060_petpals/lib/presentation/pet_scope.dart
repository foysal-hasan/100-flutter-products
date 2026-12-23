import 'package:petpals/core/core.dart';

import '../domain/application.dart';
import '../domain/care.dart';
import '../domain/home_match.dart';
import '../domain/people.dart';
import '../domain/pet.dart';
import '../domain/pet_view.dart';
import 'cubits/settings_cubit.dart';

/// Builds [PetView] snapshots from the loaded collections.
extension PetScope on BuildContext {
  /// Rebuilds the caller whenever any collection changes.
  PetView watchPets() =>
      _view(<T extends Entity>() => watch<CollectionCubit<T>>().items);

  PetView readPets() =>
      _view(<T extends Entity>() => read<CollectionCubit<T>>().items);

  PetView _view(List<T> Function<T extends Entity>() items) => PetView(
    meId: meId,
    pets: items<Pet>(),
    shelters: items<Shelter>(),
    applications: items<AdoptionApplication>(),
    tasks: items<CareTask>(),
    records: items<CareRecord>(),
    weights: items<WeighIn>(),
    alerts: items<PetAlert>(),
    sightings: items<Sighting>(),
    members: items<Member>(),
    bonds: items<Bond>(),
    reports: items<Report>(),
    home: items<HomeProfile>().firstOrNull ?? const HomeProfile(),
  );

  String get meId => read<AccountCubit>().state.user?.id ?? '';
  String get myName => read<AccountCubit>().state.user?.name ?? 'You';

  String nameOf(PetView view, String userId) => userId == view.meId
      ? myName
      : view.member(userId)?.name ?? 'Former member';

  List<Notice> watchNotices() {
    final settings = watch<SettingsCubit>().state;
    return buildNotices(
      watchPets(),
      DateTime.now(),
      remindDays: settings.remindDays,
      radiusKm: settings.alertRadiusKm.toDouble(),
    );
  }

  int watchUnread() {
    final notices = watchNotices();
    final read = watch<SettingsCubit>().state.readNotices;
    return notices.where((n) => !read.contains(n.id)).length;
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
