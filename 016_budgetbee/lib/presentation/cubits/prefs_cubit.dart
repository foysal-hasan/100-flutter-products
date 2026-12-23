import 'package:budgetbee/core/core.dart';

class Prefs extends Equatable {
  const Prefs({
    this.symbol = r'$',
    this.hideCents = false,
    this.lowAt = 0.8,
    this.dueSoonDays = 3,
    this.dismissed = const {},
  });

  final String symbol;
  final bool hideCents;

  /// Used share of an envelope that counts as running low.
  final double lowAt;
  final int dueSoonDays;

  /// Ids of alerts the user has already handled.
  final Set<String> dismissed;

  static const symbols = [r'$', '€', '£', '¥', '৳', '₹'];

  Prefs copyWith({
    String? symbol,
    bool? hideCents,
    double? lowAt,
    int? dueSoonDays,
    Set<String>? dismissed,
  }) => Prefs(
    symbol: symbol ?? this.symbol,
    hideCents: hideCents ?? this.hideCents,
    lowAt: lowAt ?? this.lowAt,
    dueSoonDays: dueSoonDays ?? this.dueSoonDays,
    dismissed: dismissed ?? this.dismissed,
  );

  /// Cents are only hidden in summaries, where [exact] is false.
  String money(num value, {bool exact = true}) =>
      Fmt.money(value, symbol: symbol, decimals: !exact && hideCents ? 0 : 2);

  @override
  List<Object?> get props => [symbol, hideCents, lowAt, dueSoonDays, dismissed];
}

/// Persisted budgeting preferences.
class PrefsCubit extends Cubit<Prefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Prefs _restore(AppServices services) {
    final store = services.preferences;
    final ns = services.namespace;
    return Prefs(
      symbol: store.getString('$ns.symbol') ?? r'$',
      hideCents: store.getBool('$ns.hideCents') ?? false,
      lowAt: store.getDouble('$ns.lowAt') ?? 0.8,
      dueSoonDays: store.getInt('$ns.dueSoonDays') ?? 3,
      dismissed: {...?store.getStringList('$ns.dismissed')},
    );
  }

  void save(Prefs prefs) {
    emit(prefs);
    final store = _services.preferences;
    final ns = _services.namespace;
    store
      ..setString('$ns.symbol', prefs.symbol)
      ..setBool('$ns.hideCents', prefs.hideCents)
      ..setDouble('$ns.lowAt', prefs.lowAt)
      ..setInt('$ns.dueSoonDays', prefs.dueSoonDays)
      ..setStringList('$ns.dismissed', prefs.dismissed.toList());
  }

  void dismiss(Iterable<String> ids) =>
      save(state.copyWith(dismissed: {...state.dismissed, ...ids}));

  void restore(String id) =>
      save(state.copyWith(dismissed: {...state.dismissed}..remove(id)));
}
