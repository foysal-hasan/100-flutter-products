import 'package:subtrack/core/core.dart';

class Prefs extends Equatable {
  const Prefs({
    this.symbol = r'$',
    this.monthlyLimit = 220,
    this.remindDays = 3,
    this.sundayFirst = false,
    this.dismissed = const {},
  });

  final String symbol;

  /// Most the user wants to spend per month; zero means no limit.
  final double monthlyLimit;
  final int remindDays;
  final bool sundayFirst;

  /// Ids of alerts the user has handled.
  final Set<String> dismissed;

  static const symbols = [r'$', '€', '£', '¥', '৳', '₹'];

  String money(num value, {int decimals = 2}) =>
      Fmt.money(value, symbol: symbol, decimals: decimals);

  Prefs copyWith({
    String? symbol,
    double? monthlyLimit,
    int? remindDays,
    bool? sundayFirst,
    Set<String>? dismissed,
  }) => Prefs(
    symbol: symbol ?? this.symbol,
    monthlyLimit: monthlyLimit ?? this.monthlyLimit,
    remindDays: remindDays ?? this.remindDays,
    sundayFirst: sundayFirst ?? this.sundayFirst,
    dismissed: dismissed ?? this.dismissed,
  );

  @override
  List<Object?> get props => [
    symbol,
    monthlyLimit,
    remindDays,
    sundayFirst,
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
      monthlyLimit: store.getDouble('$ns.monthlyLimit'),
      remindDays: store.getInt('$ns.remindDays'),
      sundayFirst: store.getBool('$ns.sundayFirst'),
      dismissed: store.getStringList('$ns.dismissed')?.toSet(),
    );
  }

  void save(Prefs prefs) {
    emit(prefs);
    final ns = _services.namespace;
    _services.preferences
      ..setString('$ns.symbol', prefs.symbol)
      ..setDouble('$ns.monthlyLimit', prefs.monthlyLimit)
      ..setInt('$ns.remindDays', prefs.remindDays)
      ..setBool('$ns.sundayFirst', prefs.sundayFirst)
      ..setStringList('$ns.dismissed', prefs.dismissed.toList());
  }

  void dismiss(Iterable<String> ids) =>
      save(state.copyWith(dismissed: {...state.dismissed, ...ids}));
}
