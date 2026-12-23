import 'dart:convert';

import 'package:fuelmate/core/core.dart';

import '../../domain/units.dart';

class Prefs extends Equatable {
  const Prefs({
    this.units = UnitSystem.metric,
    this.symbol = r'$',
    this.budgetCents = 26000,
    this.warnDays = 30,
    this.claimCentsPerKm = 42,
    this.vehicleId,
    this.readNotices = const {},
  });

  factory Prefs.fromJson(Json json) => Prefs(
    units: UnitSystem.values.byName(json['units'] as String),
    symbol: json['symbol'] as String,
    budgetCents: json['budgetCents'] as int?,
    warnDays: json['warnDays'] as int,
    claimCentsPerKm: json['claimCentsPerKm'] as int,
    vehicleId: json['vehicleId'] as String?,
    readNotices: (json['readNotices'] as List<dynamic>).cast<String>().toSet(),
  );

  final UnitSystem units;
  final String symbol;

  /// Monthly limit per vehicle; null turns budget alerts off.
  final int? budgetCents;

  /// How many days before expiry a document shows in the inbox.
  final int warnDays;

  /// Rate used to value business trips.
  final int claimCentsPerKm;

  /// Vehicle shown on every tab; null means the first one.
  final String? vehicleId;
  final Set<String> readNotices;

  String money(num cents, {int decimals = 2}) =>
      Fmt.money(cents / 100, symbol: symbol, decimals: decimals);

  Json toJson() => {
    'units': units.name,
    'symbol': symbol,
    'budgetCents': budgetCents,
    'warnDays': warnDays,
    'claimCentsPerKm': claimCentsPerKm,
    'vehicleId': vehicleId,
    'readNotices': readNotices.toList(),
  };

  Prefs copyWith({
    UnitSystem? units,
    String? symbol,
    int? Function()? budgetCents,
    int? warnDays,
    int? claimCentsPerKm,
    String? vehicleId,
    Set<String>? readNotices,
  }) => Prefs(
    units: units ?? this.units,
    symbol: symbol ?? this.symbol,
    budgetCents: budgetCents == null ? this.budgetCents : budgetCents(),
    warnDays: warnDays ?? this.warnDays,
    claimCentsPerKm: claimCentsPerKm ?? this.claimCentsPerKm,
    vehicleId: vehicleId ?? this.vehicleId,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    units,
    symbol,
    budgetCents,
    warnDays,
    claimCentsPerKm,
    vehicleId,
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

  void selectVehicle(String id) => save(state.copyWith(vehicleId: id));

  void markRead(Iterable<String> ids) =>
      save(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}

extension PrefsContext on BuildContext {
  /// Rebuilds the caller when preferences change.
  Prefs get prefs => watch<PrefsCubit>().state;
}
