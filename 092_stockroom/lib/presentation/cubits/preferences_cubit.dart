import 'package:stockroom/core/core.dart';

import '../../domain/access.dart';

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
    this.role = Role.manager,
    this.currency = Currency.usd,
    this.homeLocation = 'l1',
    this.blindCounts = false,
    this.coverDays = 14,
    this.readNotices = const {},
  });

  final Role role;
  final Currency currency;

  /// Location preselected in forms.
  final String homeLocation;

  /// Hides book stock from the person counting.
  final bool blindCounts;

  /// Days of demand a suggested order should cover after delivery.
  final int coverDays;
  final Set<String> readNotices;

  Preferences copyWith({
    Role? role,
    Currency? currency,
    String? homeLocation,
    bool? blindCounts,
    int? coverDays,
    Set<String>? readNotices,
  }) => Preferences(
    role: role ?? this.role,
    currency: currency ?? this.currency,
    homeLocation: homeLocation ?? this.homeLocation,
    blindCounts: blindCounts ?? this.blindCounts,
    coverDays: coverDays ?? this.coverDays,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    role,
    currency,
    homeLocation,
    blindCounts,
    coverDays,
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
      role: Role.values.asNameMap()[store.getString('$n.role')] ?? Role.manager,
      currency:
          Currency.values.asNameMap()[store.getString('$n.currency')] ??
          Currency.usd,
      homeLocation: store.getString('$n.homeLocation') ?? 'l1',
      blindCounts: store.getBool('$n.blindCounts') ?? false,
      coverDays: store.getInt('$n.coverDays') ?? 14,
      readNotices: {...?store.getStringList('$n.readNotices')},
    );
  }

  void set(Preferences next) {
    emit(next);
    final n = _services.namespace;
    _services.preferences
      ..setString('$n.role', next.role.name)
      ..setString('$n.currency', next.currency.name)
      ..setString('$n.homeLocation', next.homeLocation)
      ..setBool('$n.blindCounts', next.blindCounts)
      ..setInt('$n.coverDays', next.coverDays)
      ..setStringList('$n.readNotices', next.readNotices.toList());
  }

  void markRead(Iterable<String> ids) =>
      set(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}

extension PreferencesContext on BuildContext {
  Role get role => watch<PreferencesCubit>().state.role;

  /// Amount in the preferred currency.
  String money(num value, {int decimals = 2}) => Fmt.money(
    value,
    symbol: watch<PreferencesCubit>().state.currency.symbol,
    decimals: decimals,
  );
}
