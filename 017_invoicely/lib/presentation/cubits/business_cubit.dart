import 'package:invoicely/core/core.dart';

/// How the user's business appears on documents, and defaults for new ones.
class Business extends Equatable {
  const Business({
    this.name = 'Morgan Design',
    this.address = '27 Tannery Yard, Brindle',
    this.taxId = 'TX 482 115 90',
    this.payTo = 'Brindle Savings, account 0042 7781 20',
    this.prefix = 'INV',
    this.symbol = r'$',
    this.taxPercent = 10,
    this.termDays = 14,
  });

  final String name;
  final String address;
  final String taxId;

  /// Payment instructions printed on invoices.
  final String payTo;
  final String prefix;
  final String symbol;
  final double taxPercent;

  /// Payment terms for new clients.
  final int termDays;

  static const symbols = [r'$', '€', '£', '¥', '৳', '₹'];
  static const termChoices = [7, 14, 21, 30, 45, 60];

  String code(int number) => '$prefix-${number.toString().padLeft(4, '0')}';

  String estimateCode(int number) => 'EST-${number.toString().padLeft(4, '0')}';

  String money(num value, {int decimals = 2}) =>
      Fmt.money(value, symbol: symbol, decimals: decimals);

  Business copyWith({
    String? name,
    String? address,
    String? taxId,
    String? payTo,
    String? prefix,
    String? symbol,
    double? taxPercent,
    int? termDays,
  }) => Business(
    name: name ?? this.name,
    address: address ?? this.address,
    taxId: taxId ?? this.taxId,
    payTo: payTo ?? this.payTo,
    prefix: prefix ?? this.prefix,
    symbol: symbol ?? this.symbol,
    taxPercent: taxPercent ?? this.taxPercent,
    termDays: termDays ?? this.termDays,
  );

  @override
  List<Object?> get props => [
    name,
    address,
    taxId,
    payTo,
    prefix,
    symbol,
    taxPercent,
    termDays,
  ];
}

/// Persisted business profile.
class BusinessCubit extends Cubit<Business> {
  BusinessCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Business _restore(AppServices services) {
    final store = services.preferences;
    String key(String name) => '${services.namespace}.business.$name';
    return const Business().copyWith(
      name: store.getString(key('name')),
      address: store.getString(key('address')),
      taxId: store.getString(key('taxId')),
      payTo: store.getString(key('payTo')),
      prefix: store.getString(key('prefix')),
      symbol: store.getString(key('symbol')),
      taxPercent: store.getDouble(key('taxPercent')),
      termDays: store.getInt(key('termDays')),
    );
  }

  void save(Business value) {
    emit(value);
    String key(String name) => '${_services.namespace}.business.$name';
    _services.preferences
      ..setString(key('name'), value.name)
      ..setString(key('address'), value.address)
      ..setString(key('taxId'), value.taxId)
      ..setString(key('payTo'), value.payTo)
      ..setString(key('prefix'), value.prefix)
      ..setString(key('symbol'), value.symbol)
      ..setDouble(key('taxPercent'), value.taxPercent)
      ..setInt(key('termDays'), value.termDays);
  }
}
