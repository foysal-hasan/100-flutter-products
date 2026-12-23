import 'package:ridewave/core/core.dart';

import '../../domain/pricing.dart';

class RideSettings extends Equatable {
  const RideSettings({
    this.defaultType = RideType.wave,
    this.miles = false,
    this.quiet = false,
    this.tipPercent = 0,
    this.budgetCents = 25000,
    this.readInbox = const {},
  });

  final RideType defaultType;
  final bool miles;

  /// Tells the driver the rider prefers silence.
  final bool quiet;

  /// Preselected tip on the rating sheet.
  final int tipPercent;

  /// Monthly spending limit; zero turns alerts off.
  final int budgetCents;
  final Set<String> readInbox;

  String distance(double km) => miles
      ? '${(km * 0.621371).toStringAsFixed(1)} mi'
      : '${km.toStringAsFixed(1)} km';

  RideSettings copyWith({
    RideType? defaultType,
    bool? miles,
    bool? quiet,
    int? tipPercent,
    int? budgetCents,
    Set<String>? readInbox,
  }) => RideSettings(
    defaultType: defaultType ?? this.defaultType,
    miles: miles ?? this.miles,
    quiet: quiet ?? this.quiet,
    tipPercent: tipPercent ?? this.tipPercent,
    budgetCents: budgetCents ?? this.budgetCents,
    readInbox: readInbox ?? this.readInbox,
  );

  @override
  List<Object?> get props => [
    defaultType,
    miles,
    quiet,
    tipPercent,
    budgetCents,
    readInbox,
  ];
}

/// Persisted ride preferences and inbox read state.
class SettingsCubit extends Cubit<RideSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static RideSettings _restore(AppServices services) {
    final p = services.preferences;
    final n = services.namespace;
    const fallback = RideSettings();
    return RideSettings(
      defaultType:
          RideType.values.asNameMap()[p.getString('$n.defaultType')] ??
          fallback.defaultType,
      miles: p.getBool('$n.miles') ?? fallback.miles,
      quiet: p.getBool('$n.quiet') ?? fallback.quiet,
      tipPercent: p.getInt('$n.tipPercent') ?? fallback.tipPercent,
      budgetCents: p.getInt('$n.budgetCents') ?? fallback.budgetCents,
      readInbox: (p.getStringList('$n.readInbox') ?? const []).toSet(),
    );
  }

  void change(RideSettings next) {
    emit(next);
    final p = _services.preferences;
    final n = _services.namespace;
    p
      ..setString('$n.defaultType', next.defaultType.name)
      ..setBool('$n.miles', next.miles)
      ..setBool('$n.quiet', next.quiet)
      ..setInt('$n.tipPercent', next.tipPercent)
      ..setInt('$n.budgetCents', next.budgetCents)
      ..setStringList('$n.readInbox', next.readInbox.toList());
  }

  void markRead(Iterable<String> ids) =>
      change(state.copyWith(readInbox: {...state.readInbox, ...ids}));
}
