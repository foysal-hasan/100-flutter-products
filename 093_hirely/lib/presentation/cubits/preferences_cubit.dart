import 'package:hirely/core/core.dart';

enum SalaryPeriod {
  year('Per year'),
  month('Per month');

  const SalaryPeriod(this.label);

  final String label;
}

enum Currency {
  eur('Euro', '€'),
  usd('US dollar', r'$'),
  gbp('Pound sterling', '£');

  const Currency(this.label, this.symbol);

  final String label;
  final String symbol;
}

class Preferences extends Equatable {
  const Preferences({
    this.period = SalaryPeriod.year,
    this.currency = Currency.eur,
    this.followUpDays = 7,
    this.showMatch = true,
    this.readNotices = const {},
  });

  final SalaryPeriod period;
  final Currency currency;

  /// Days of silence before a follow-up reminder.
  final int followUpDays;
  final bool showMatch;
  final Set<String> readNotices;

  /// [min] and [max] are annual thousands.
  String salary(int min, int max) {
    if (period == SalaryPeriod.year) {
      return '${currency.symbol}${min}k – ${max}k';
    }
    String month(int k) => Fmt.number((k * 1000 / 12 / 10).round() * 10);
    return '${currency.symbol}${month(min)} – ${month(max)} a month';
  }

  Preferences copyWith({
    SalaryPeriod? period,
    Currency? currency,
    int? followUpDays,
    bool? showMatch,
    Set<String>? readNotices,
  }) => Preferences(
    period: period ?? this.period,
    currency: currency ?? this.currency,
    followUpDays: followUpDays ?? this.followUpDays,
    showMatch: showMatch ?? this.showMatch,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    period,
    currency,
    followUpDays,
    showMatch,
    readNotices,
  ];
}

/// Persisted product preferences.
class PreferencesCubit extends Cubit<Preferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Preferences _restore(AppServices services) {
    final store = services.preferences;
    final n = services.namespace;
    return Preferences(
      period:
          SalaryPeriod.values.asNameMap()[store.getString('$n.period')] ??
          SalaryPeriod.year,
      currency:
          Currency.values.asNameMap()[store.getString('$n.currency')] ??
          Currency.eur,
      followUpDays: store.getInt('$n.followUpDays') ?? 7,
      showMatch: store.getBool('$n.showMatch') ?? true,
      readNotices: {...?store.getStringList('$n.readNotices')},
    );
  }

  void set(Preferences next) {
    emit(next);
    final n = _services.namespace;
    _services.preferences
      ..setString('$n.period', next.period.name)
      ..setString('$n.currency', next.currency.name)
      ..setInt('$n.followUpDays', next.followUpDays)
      ..setBool('$n.showMatch', next.showMatch)
      ..setStringList('$n.readNotices', next.readNotices.toList());
  }

  void markRead(Iterable<String> ids) =>
      set(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}
