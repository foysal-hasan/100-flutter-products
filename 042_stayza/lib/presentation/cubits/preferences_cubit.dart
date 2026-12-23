import 'package:stayza/core/core.dart';

class StayPreferences extends Equatable {
  const StayPreferences({
    this.showTotal = false,
    this.adults = 2,
    this.onlyRefundable = false,
    this.recent = const [],
    this.readNotices = const {},
  });

  /// Shows stay totals with fees on cards instead of nightly prices.
  final bool showTotal;

  /// Party size preset in new searches and bookings.
  final int adults;

  /// Starts every search without strict cancellation policies.
  final bool onlyRefundable;

  /// Recently opened listings, newest first.
  final List<String> recent;
  final Set<String> readNotices;

  @override
  List<Object?> get props => [
    showTotal, adults, onlyRefundable, recent, readNotices, //
  ];
}

class PreferencesCubit extends Cubit<StayPreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  static const _maxRecent = 6;

  final AppServices _services;

  static StayPreferences _restore(AppServices services) {
    final p = services.preferences;
    final n = services.namespace;
    return StayPreferences(
      showTotal: p.getBool('$n.showTotal') ?? false,
      adults: p.getInt('$n.adults') ?? 2,
      onlyRefundable: p.getBool('$n.onlyRefundable') ?? false,
      recent: p.getStringList('$n.recent') ?? const [],
      readNotices: {...?p.getStringList('$n.readNotices')},
    );
  }

  String _key(String name) => '${_services.namespace}.$name';
  void _refresh() => emit(_restore(_services));

  void setShowTotal(bool value) {
    _services.preferences.setBool(_key('showTotal'), value);
    _refresh();
  }

  void setAdults(int value) {
    _services.preferences.setInt(_key('adults'), value);
    _refresh();
  }

  void setOnlyRefundable(bool value) {
    _services.preferences.setBool(_key('onlyRefundable'), value);
    _refresh();
  }

  void visited(String listingId) {
    _services.preferences.setStringList(
      _key('recent'),
      [
        listingId,
        ...state.recent.where((id) => id != listingId),
      ].take(_maxRecent).toList(),
    );
    _refresh();
  }

  void clearRecent() {
    _services.preferences.remove(_key('recent'));
    _refresh();
  }

  void markRead(Iterable<String> ids) {
    _services.preferences.setStringList(_key('readNotices'), [
      ...{...state.readNotices, ...ids},
    ]);
    _refresh();
  }
}
