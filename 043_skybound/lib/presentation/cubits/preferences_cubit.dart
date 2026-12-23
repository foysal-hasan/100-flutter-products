import 'package:skybound/core/core.dart';

import '../../domain/fares.dart';
import '../../domain/seats.dart';

class FlyerPreferences extends Equatable {
  const FlyerPreferences({
    this.home = 'DAC',
    this.cabin = CabinClass.economy,
    this.seat = SeatPreference.window,
    this.recent = const [],
    this.readNotices = const {},
  });

  /// Departure airport of new searches.
  final String home;
  final CabinClass cabin;

  /// Used when seats are suggested.
  final SeatPreference seat;

  /// Recent routes as `FROM-TO`, newest first.
  final List<String> recent;
  final Set<String> readNotices;

  @override
  List<Object?> get props => [home, cabin, seat, recent, readNotices];
}

class PreferencesCubit extends Cubit<FlyerPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static FlyerPreferences _restore(AppServices services) {
    final p = services.preferences;
    final n = services.namespace;
    return FlyerPreferences(
      home: p.getString('$n.home') ?? 'DAC',
      cabin:
          CabinClass.values.asNameMap()[p.getString('$n.cabin')] ??
          CabinClass.economy,
      seat:
          SeatPreference.values.asNameMap()[p.getString('$n.seat')] ??
          SeatPreference.window,
      recent: p.getStringList('$n.recent') ?? const [],
      readNotices: {...?p.getStringList('$n.readNotices')},
    );
  }

  void _write(String name, Object value) {
    final key = '${_services.namespace}.$name';
    value is List<String>
        ? _services.preferences.setStringList(key, value)
        : _services.preferences.setString(key, '$value');
    emit(_restore(_services));
  }

  void setHome(String code) => _write('home', code);
  void setCabin(CabinClass cabin) => _write('cabin', cabin.name);
  void setSeat(SeatPreference seat) => _write('seat', seat.name);

  void searched(String from, String to) =>
      _write('recent', {'$from-$to', ...state.recent}.take(4).toList());

  void markRead(Iterable<String> ids) => _write('readNotices', [
    ...{...state.readNotices, ...ids},
  ]);
}
