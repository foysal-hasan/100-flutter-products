import 'package:campnest/core/core.dart';

class CampSettings extends Equatable {
  const CampSettings({
    this.guests = 2,
    this.pets = 0,
    this.autoPack = true,
    this.weekStartsMonday = true,
    this.readInbox = const {},
  });

  /// Usual party, used for every new booking.
  final int guests;
  final int pets;

  /// Creates a packing list right after booking.
  final bool autoPack;
  final bool weekStartsMonday;
  final Set<String> readInbox;

  CampSettings copyWith({
    int? guests,
    int? pets,
    bool? autoPack,
    bool? weekStartsMonday,
    Set<String>? readInbox,
  }) => CampSettings(
    guests: guests ?? this.guests,
    pets: pets ?? this.pets,
    autoPack: autoPack ?? this.autoPack,
    weekStartsMonday: weekStartsMonday ?? this.weekStartsMonday,
    readInbox: readInbox ?? this.readInbox,
  );

  @override
  List<Object?> get props => [
    guests,
    pets,
    autoPack,
    weekStartsMonday,
    readInbox,
  ];
}

/// Persisted camping preferences and inbox read state.
class SettingsCubit extends Cubit<CampSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static CampSettings _restore(AppServices services) {
    final p = services.preferences;
    final n = services.namespace;
    const fallback = CampSettings();
    return CampSettings(
      guests: p.getInt('$n.guests') ?? fallback.guests,
      pets: p.getInt('$n.pets') ?? fallback.pets,
      autoPack: p.getBool('$n.autoPack') ?? fallback.autoPack,
      weekStartsMonday:
          p.getBool('$n.weekStartsMonday') ?? fallback.weekStartsMonday,
      readInbox: (p.getStringList('$n.readInbox') ?? const []).toSet(),
    );
  }

  void change(CampSettings next) {
    emit(next);
    final n = _services.namespace;
    _services.preferences
      ..setInt('$n.guests', next.guests)
      ..setInt('$n.pets', next.pets)
      ..setBool('$n.autoPack', next.autoPack)
      ..setBool('$n.weekStartsMonday', next.weekStartsMonday)
      ..setStringList('$n.readInbox', next.readInbox.toList());
  }

  void markRead(Iterable<String> ids) =>
      change(state.copyWith(readInbox: {...state.readInbox, ...ids}));
}
