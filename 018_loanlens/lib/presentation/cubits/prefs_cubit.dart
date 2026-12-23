import 'package:loanlens/core/core.dart';

import '../../domain/planning.dart';

class Prefs extends Equatable {
  const Prefs({
    this.symbol = r'$',
    this.monthlyIncome = 6400,
    this.debtShare = 0.36,
    this.dueSoonDays = 7,
    this.planExtra = 200,
    this.strategy = PayoffStrategy.avalanche,
  });

  final String symbol;
  final double monthlyIncome;

  /// Part of the income the user is willing to spend on debts.
  final double debtShare;
  final int dueSoonDays;

  /// Extra money per month in the payoff plan.
  final double planExtra;
  final PayoffStrategy strategy;

  static const symbols = [r'$', '€', '£', '¥', '৳', '₹'];
  static final shares = {
    0.28: 'Careful, 28%',
    0.36: 'Balanced, 36%',
    0.43: 'Stretched, 43%',
  };

  String money(num value, {int decimals = 2}) =>
      Fmt.money(value, symbol: symbol, decimals: decimals);

  Prefs copyWith({
    String? symbol,
    double? monthlyIncome,
    double? debtShare,
    int? dueSoonDays,
    double? planExtra,
    PayoffStrategy? strategy,
  }) => Prefs(
    symbol: symbol ?? this.symbol,
    monthlyIncome: monthlyIncome ?? this.monthlyIncome,
    debtShare: debtShare ?? this.debtShare,
    dueSoonDays: dueSoonDays ?? this.dueSoonDays,
    planExtra: planExtra ?? this.planExtra,
    strategy: strategy ?? this.strategy,
  );

  @override
  List<Object?> get props => [
    symbol,
    monthlyIncome,
    debtShare,
    dueSoonDays,
    planExtra,
    strategy,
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
      monthlyIncome: store.getDouble('$ns.monthlyIncome'),
      debtShare: store.getDouble('$ns.debtShare'),
      dueSoonDays: store.getInt('$ns.dueSoonDays'),
      planExtra: store.getDouble('$ns.planExtra'),
      strategy: PayoffStrategy.values
          .asNameMap()[store.getString('$ns.strategy')],
    );
  }

  void save(Prefs prefs) {
    emit(prefs);
    final ns = _services.namespace;
    _services.preferences
      ..setString('$ns.symbol', prefs.symbol)
      ..setDouble('$ns.monthlyIncome', prefs.monthlyIncome)
      ..setDouble('$ns.debtShare', prefs.debtShare)
      ..setInt('$ns.dueSoonDays', prefs.dueSoonDays)
      ..setDouble('$ns.planExtra', prefs.planExtra)
      ..setString('$ns.strategy', prefs.strategy.name);
  }
}
