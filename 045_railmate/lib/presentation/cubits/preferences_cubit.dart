import 'package:railmate/core/core.dart';

import '../../domain/fares.dart';
import '../../domain/seats.dart';

/// How long the traveller needs to change trains.
enum WalkingPace {
  quick('Quick', 4),
  normal('Normal', 7),
  relaxed('Relaxed', 12);

  const WalkingPace(this.label, this.minutes);

  final String label;
  final int minutes;
}

class RailPreferences extends Equatable {
  const RailPreferences({
    this.home = 'northgate',
    this.card = Railcard.none,
    this.pace = WalkingPace.normal,
    this.seat = SeatWish.window,
    this.recent = const [],
    this.readNotices = const {},
  });

  final String home;
  final Railcard card;
  final WalkingPace pace;
  final SeatWish seat;

  /// Recent searches as `from>to`, newest first.
  final List<String> recent;
  final Set<String> readNotices;

  @override
  List<Object?> get props => [home, card, pace, seat, recent, readNotices];
}

class PreferencesCubit extends Cubit<RailPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static RailPreferences _restore(AppServices services) {
    final p = services.preferences;
    final n = services.namespace;
    return RailPreferences(
      home: p.getString('$n.home') ?? 'northgate',
      card:
          Railcard.values.asNameMap()[p.getString('$n.card')] ?? Railcard.none,
      pace:
          WalkingPace.values.asNameMap()[p.getString('$n.pace')] ??
          WalkingPace.normal,
      seat:
          SeatWish.values.asNameMap()[p.getString('$n.seat')] ??
          SeatWish.window,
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

  void setHome(String stationId) => _write('home', stationId);
  void setCard(Railcard card) => _write('card', card.name);
  void setPace(WalkingPace pace) => _write('pace', pace.name);
  void setSeat(SeatWish seat) => _write('seat', seat.name);

  void searched(String from, String to) =>
      _write('recent', {'$from>$to', ...state.recent}.take(4).toList());

  void markRead(Iterable<String> ids) => _write('readNotices', [
    ...{...state.readNotices, ...ids},
  ]);
}
