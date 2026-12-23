import 'package:pipeline_crm/core/core.dart';

import '../../domain/team.dart';

enum Currency {
  usd('US dollar', r'$'),
  eur('Euro', '€'),
  gbp('Pound sterling', '£');

  const Currency(this.label, this.symbol);

  final String label;
  final String symbol;
}

class Preferences extends Equatable {
  const Preferences({
    this.role = Role.rep,
    this.currency = Currency.usd,
    this.boardView = true,
    this.idleAlerts = true,
    this.quoteValidity = 30,
    this.readNotices = const {},
  });

  final Role role;
  final Currency currency;

  /// Pipeline opens as a board; as a list when false.
  final bool boardView;
  final bool idleAlerts;

  /// Days a new quote stays valid.
  final int quoteValidity;
  final Set<String> readNotices;

  Access get access => Access(role);

  Preferences copyWith({
    Role? role,
    Currency? currency,
    bool? boardView,
    bool? idleAlerts,
    int? quoteValidity,
    Set<String>? readNotices,
  }) => Preferences(
    role: role ?? this.role,
    currency: currency ?? this.currency,
    boardView: boardView ?? this.boardView,
    idleAlerts: idleAlerts ?? this.idleAlerts,
    quoteValidity: quoteValidity ?? this.quoteValidity,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    role,
    currency,
    boardView,
    idleAlerts,
    quoteValidity,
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
      role: Role.values.asNameMap()[store.getString('$n.role')] ?? Role.rep,
      currency:
          Currency.values.asNameMap()[store.getString('$n.currency')] ??
          Currency.usd,
      boardView: store.getBool('$n.boardView') ?? true,
      idleAlerts: store.getBool('$n.idleAlerts') ?? true,
      quoteValidity: store.getInt('$n.quoteValidity') ?? 30,
      readNotices: {...?store.getStringList('$n.readNotices')},
    );
  }

  void set(Preferences next) {
    emit(next);
    final store = _services.preferences;
    final n = _services.namespace;
    store
      ..setString('$n.role', next.role.name)
      ..setString('$n.currency', next.currency.name)
      ..setBool('$n.boardView', next.boardView)
      ..setBool('$n.idleAlerts', next.idleAlerts)
      ..setInt('$n.quoteValidity', next.quoteValidity)
      ..setStringList('$n.readNotices', next.readNotices.toList());
  }

  void markRead(Iterable<String> ids) =>
      set(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}

extension MoneyContext on BuildContext {
  /// Whole amounts in the preferred currency.
  String money(num value) => Fmt.money(
    value,
    symbol: watch<PreferencesCubit>().state.currency.symbol,
    decimals: 0,
  );

  String cents(int cents) => Fmt.money(
    cents / 100,
    symbol: watch<PreferencesCubit>().state.currency.symbol,
  );

  Access get access => watch<PreferencesCubit>().state.access;
}
