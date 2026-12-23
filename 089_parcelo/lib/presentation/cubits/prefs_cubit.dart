import 'dart:convert';

import 'package:parcelo/core/core.dart';

class Prefs extends Equatable {
  const Prefs({
    this.autoArchiveDays = 14,
    this.onlyImportant = false,
    this.weekStartsSunday = false,
    this.symbol = r'$',
    this.readNotices = const {},
  });

  factory Prefs.fromJson(Json json) => Prefs(
    autoArchiveDays: json['autoArchiveDays'] as int?,
    onlyImportant: json['onlyImportant'] as bool,
    weekStartsSunday: json['weekStartsSunday'] as bool,
    symbol: json['symbol'] as String,
    readNotices: (json['readNotices'] as List<dynamic>).cast<String>().toSet(),
  );

  /// Null keeps finished parcels in the list until archived by hand.
  final int? autoArchiveDays;

  /// Leaves routine scans out of the inbox.
  final bool onlyImportant;
  final bool weekStartsSunday;
  final String symbol;
  final Set<String> readNotices;

  String money(int cents) => Fmt.money(cents / 100, symbol: symbol);

  Json toJson() => {
    'autoArchiveDays': autoArchiveDays,
    'onlyImportant': onlyImportant,
    'weekStartsSunday': weekStartsSunday,
    'symbol': symbol,
    'readNotices': readNotices.toList(),
  };

  Prefs copyWith({
    int? Function()? autoArchiveDays,
    bool? onlyImportant,
    bool? weekStartsSunday,
    String? symbol,
    Set<String>? readNotices,
  }) => Prefs(
    autoArchiveDays: autoArchiveDays == null
        ? this.autoArchiveDays
        : autoArchiveDays(),
    onlyImportant: onlyImportant ?? this.onlyImportant,
    weekStartsSunday: weekStartsSunday ?? this.weekStartsSunday,
    symbol: symbol ?? this.symbol,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    autoArchiveDays,
    onlyImportant,
    weekStartsSunday,
    symbol,
    readNotices,
  ];
}

/// Persisted product preferences.
class PrefsCubit extends Cubit<Prefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Prefs _restore(AppServices services) {
    final stored = services.preferences.getString(
      '${services.namespace}.prefs',
    );
    return stored == null
        ? const Prefs()
        : Prefs.fromJson(jsonDecode(stored) as Json);
  }

  void save(Prefs prefs) {
    emit(prefs);
    _services.preferences.setString(
      '${_services.namespace}.prefs',
      jsonEncode(prefs.toJson()),
    );
  }

  void markRead(Iterable<String> ids) =>
      save(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}

extension PrefsContext on BuildContext {
  /// Rebuilds the caller when preferences change.
  Prefs get prefs => watch<PrefsCubit>().state;
}
