import 'package:salonly/core/core.dart';

enum SalonRole {
  guest('Guest', 'Book and manage your own visits'),
  frontDesk('Front desk', 'Run the day: check in, take payment, edit the menu');

  const SalonRole(this.label, this.summary);

  final String label;
  final String summary;
}

class SalonPrefs extends Equatable {
  const SalonPrefs({
    this.role = SalonRole.guest,
    this.favourites = const {},
    this.preferredArtist = '',
    this.reminderHours = 48,
    this.seenNotices = const {},
  });

  final SalonRole role;

  /// Ids of saved services.
  final Set<String> favourites;

  /// Preselected when booking; empty means anyone.
  final String preferredArtist;
  final int reminderHours;
  final Set<String> seenNotices;

  bool get isStaff => role == SalonRole.frontDesk;

  SalonPrefs copyWith({
    SalonRole? role,
    Set<String>? favourites,
    String? preferredArtist,
    int? reminderHours,
    Set<String>? seenNotices,
  }) => SalonPrefs(
    role: role ?? this.role,
    favourites: favourites ?? this.favourites,
    preferredArtist: preferredArtist ?? this.preferredArtist,
    reminderHours: reminderHours ?? this.reminderHours,
    seenNotices: seenNotices ?? this.seenNotices,
  );

  @override
  List<Object?> get props => [
    role,
    favourites,
    preferredArtist,
    reminderHours,
    seenNotices,
  ];
}

/// Preferences of this device.
class PrefsCubit extends Cubit<SalonPrefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static SalonPrefs _restore(AppServices s) {
    final p = s.preferences;
    final prefix = '${s.namespace}.prefs';
    const fallback = SalonPrefs();
    return SalonPrefs(
      role:
          SalonRole.values.asNameMap()[p.getString('$prefix.role')] ??
          fallback.role,
      favourites: {...?p.getStringList('$prefix.favourites')},
      preferredArtist: p.getString('$prefix.preferredArtist') ?? '',
      reminderHours:
          p.getInt('$prefix.reminderHours') ?? fallback.reminderHours,
      seenNotices: {...?p.getStringList('$prefix.seenNotices')},
    );
  }

  void save(SalonPrefs next) {
    final prefix = '${_services.namespace}.prefs';
    _services.preferences
      ..setString('$prefix.role', next.role.name)
      ..setStringList('$prefix.favourites', next.favourites.toList())
      ..setString('$prefix.preferredArtist', next.preferredArtist)
      ..setInt('$prefix.reminderHours', next.reminderHours)
      ..setStringList('$prefix.seenNotices', next.seenNotices.toList());
    emit(next);
  }

  void toggleFavourite(String serviceId) => save(
    state.copyWith(
      favourites: state.favourites.contains(serviceId)
          ? ({...state.favourites}..remove(serviceId))
          : {...state.favourites, serviceId},
    ),
  );

  void markSeen(Iterable<String> ids) =>
      save(state.copyWith(seenNotices: {...state.seenNotices, ...ids}));
}
