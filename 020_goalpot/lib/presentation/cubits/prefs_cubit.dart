import 'package:goalpot/core/core.dart';

class Prefs extends Equatable {
  const Prefs({
    this.symbol = r'$',
    this.monthlyTarget = 2000,
    this.warnWhenBehind = true,
    this.capAtTarget = true,
    this.dismissed = const {},
  });

  final String symbol;

  /// What the user wants to put aside each month.
  final double monthlyTarget;
  final bool warnWhenBehind;

  /// Warns before a deposit goes past the target.
  final bool capAtTarget;

  /// Ids of alerts the user has read.
  final Set<String> dismissed;

  static const symbols = [r'$', '€', '£', '¥', '৳', '₹'];

  String money(num value, {int decimals = 2}) =>
      Fmt.money(value, symbol: symbol, decimals: decimals);

  Prefs copyWith({
    String? symbol,
    double? monthlyTarget,
    bool? warnWhenBehind,
    bool? capAtTarget,
    Set<String>? dismissed,
  }) => Prefs(
    symbol: symbol ?? this.symbol,
    monthlyTarget: monthlyTarget ?? this.monthlyTarget,
    warnWhenBehind: warnWhenBehind ?? this.warnWhenBehind,
    capAtTarget: capAtTarget ?? this.capAtTarget,
    dismissed: dismissed ?? this.dismissed,
  );

  @override
  List<Object?> get props => [
    symbol,
    monthlyTarget,
    warnWhenBehind,
    capAtTarget,
    dismissed,
  ];
}

class PrefsCubit extends Cubit<Prefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Prefs _restore(AppServices services) {
    final store = services.preferences;
    final ns = services.namespace;
    return const Prefs().copyWith(
      symbol: store.getString('$ns.symbol'),
      monthlyTarget: store.getDouble('$ns.monthlyTarget'),
      warnWhenBehind: store.getBool('$ns.warnWhenBehind'),
      capAtTarget: store.getBool('$ns.capAtTarget'),
      dismissed: store.getStringList('$ns.dismissed')?.toSet(),
    );
  }

  void save(Prefs prefs) {
    emit(prefs);
    final ns = _services.namespace;
    _services.preferences
      ..setString('$ns.symbol', prefs.symbol)
      ..setDouble('$ns.monthlyTarget', prefs.monthlyTarget)
      ..setBool('$ns.warnWhenBehind', prefs.warnWhenBehind)
      ..setBool('$ns.capAtTarget', prefs.capAtTarget)
      ..setStringList('$ns.dismissed', prefs.dismissed.toList());
  }

  void dismiss(Iterable<String> ids) =>
      save(state.copyWith(dismissed: {...state.dismissed, ...ids}));
}
