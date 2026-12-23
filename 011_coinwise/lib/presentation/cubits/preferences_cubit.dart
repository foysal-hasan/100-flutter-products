import 'package:coinwise/core/core.dart';

import '../../domain/period.dart';

/// Currencies the ledger can be kept in, with symbol and decimals.
enum LedgerCurrency {
  usd(r'$', 2),
  eur('€', 2),
  gbp('£', 2),
  bdt('৳', 2),
  jpy('¥', 0);

  const LedgerCurrency(this.symbol, this.decimals);

  final String symbol;
  final int decimals;

  String get code => name.toUpperCase();
}

class Preferences extends Equatable {
  const Preferences({
    this.currency = LedgerCurrency.usd,
    this.startDay = 1,
    this.lowBalance = 50,
    this.billNoticeDays = 3,
  });

  final LedgerCurrency currency;

  /// Day of the month a budget period starts on.
  final int startDay;

  /// Accounts below this balance raise an alert.
  final double lowBalance;
  final int billNoticeDays;

  String money(double value, {bool whole = false}) => Fmt.money(
    value,
    symbol: currency.symbol,
    decimals: whole ? 0 : currency.decimals,
  );

  /// Always carries a plus or minus sign.
  String signed(double value) =>
      '${value < 0 ? '-' : '+'}${money(value.abs())}';

  Period periodOf(DateTime day) => Period.containing(day, startDay: startDay);

  @override
  List<Object?> get props => [currency, startDay, lowBalance, billNoticeDays];
}

class PreferencesCubit extends Cubit<Preferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Preferences _restore(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    return Preferences(
      currency:
          LedgerCurrency.values.asNameMap()[p.getString('$n.currency')] ??
          LedgerCurrency.usd,
      startDay: p.getInt('$n.startDay') ?? 1,
      lowBalance: p.getDouble('$n.lowBalance') ?? 50,
      billNoticeDays: p.getInt('$n.billNotice') ?? 3,
    );
  }

  void set({
    LedgerCurrency? currency,
    int? startDay,
    double? lowBalance,
    int? billNoticeDays,
  }) {
    final next = Preferences(
      currency: currency ?? state.currency,
      startDay: startDay ?? state.startDay,
      lowBalance: lowBalance ?? state.lowBalance,
      billNoticeDays: billNoticeDays ?? state.billNoticeDays,
    );
    final p = _services.preferences;
    final n = _services.namespace;
    p
      ..setString('$n.currency', next.currency.name)
      ..setInt('$n.startDay', next.startDay)
      ..setDouble('$n.lowBalance', next.lowBalance)
      ..setInt('$n.billNotice', next.billNoticeDays);
    emit(next);
  }
}

/// Ids of alerts the user has opened.
class ReadAlertsCubit extends Cubit<Set<String>> {
  ReadAlertsCubit(this._services)
    : super(
        _services.preferences.getStringList(_key(_services))?.toSet() ?? {},
      );

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.readAlerts';

  void markRead(Iterable<String> ids) {
    final next = {...state, ...ids};
    if (next.length == state.length) return;
    _services.preferences.setStringList(_key(_services), next.toList());
    emit(next);
  }
}
