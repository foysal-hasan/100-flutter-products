import 'package:posly/core/core.dart';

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
    this.taxPercent = 8,
    this.askForTips = true,
    this.shopName = 'Copper Kettle Café',
    this.receiptFooter = 'Thank you. See you soon!',
    this.readNotices = const {},
  });

  final Role role;
  final Currency currency;

  /// Rate of new tickets.
  final double taxPercent;
  final bool askForTips;
  final String shopName;
  final String receiptFooter;
  final Set<String> readNotices;

  String money(int cents) => Fmt.money(cents / 100, symbol: currency.symbol);

  Preferences copyWith({
    Role? role,
    Currency? currency,
    double? taxPercent,
    bool? askForTips,
    String? shopName,
    String? receiptFooter,
    Set<String>? readNotices,
  }) => Preferences(
    role: role ?? this.role,
    currency: currency ?? this.currency,
    taxPercent: taxPercent ?? this.taxPercent,
    askForTips: askForTips ?? this.askForTips,
    shopName: shopName ?? this.shopName,
    receiptFooter: receiptFooter ?? this.receiptFooter,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    role,
    currency,
    taxPercent,
    askForTips,
    shopName,
    receiptFooter,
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
    const defaults = Preferences();
    return Preferences(
      role:
          Role.values.asNameMap()[store.getString('$n.role')] ?? defaults.role,
      currency:
          Currency.values.asNameMap()[store.getString('$n.currency')] ??
          defaults.currency,
      taxPercent: store.getDouble('$n.taxPercent') ?? defaults.taxPercent,
      askForTips: store.getBool('$n.askForTips') ?? defaults.askForTips,
      shopName: store.getString('$n.shopName') ?? defaults.shopName,
      receiptFooter:
          store.getString('$n.receiptFooter') ?? defaults.receiptFooter,
      readNotices: {...?store.getStringList('$n.readNotices')},
    );
  }

  void set(Preferences next) {
    emit(next);
    final n = _services.namespace;
    _services.preferences
      ..setString('$n.role', next.role.name)
      ..setString('$n.currency', next.currency.name)
      ..setDouble('$n.taxPercent', next.taxPercent)
      ..setBool('$n.askForTips', next.askForTips)
      ..setString('$n.shopName', next.shopName)
      ..setString('$n.receiptFooter', next.receiptFooter)
      ..setStringList('$n.readNotices', next.readNotices.toList());
  }

  void markRead(Iterable<String> ids) =>
      set(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}

extension PreferencesContext on BuildContext {
  Role get role => watch<PreferencesCubit>().state.role;

  /// [cents] in the shop's currency.
  String money(int cents) => watch<PreferencesCubit>().state.money(cents);
}
