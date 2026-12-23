import 'package:brewhouse/core/core.dart';

import '../../domain/drink_config.dart';

class CoffeePreferences extends Equatable {
  const CoffeePreferences({
    this.storeId = 's1',
    this.milk = Milk.whole,
    this.size = CupSize.medium,
    this.caffeineLimit = 400,
    this.payWithCard = true,
    this.readActivity = const {},
  });

  final String storeId;

  /// New drinks start with this milk and size.
  final Milk milk;
  final CupSize size;

  /// Milligrams per day.
  final int caffeineLimit;
  final bool payWithCard;
  final Set<String> readActivity;

  DrinkConfig get defaultConfig => DrinkConfig(milk: milk, size: size);

  CoffeePreferences copyWith({
    String? storeId,
    Milk? milk,
    CupSize? size,
    int? caffeineLimit,
    bool? payWithCard,
    Set<String>? readActivity,
  }) => CoffeePreferences(
    storeId: storeId ?? this.storeId,
    milk: milk ?? this.milk,
    size: size ?? this.size,
    caffeineLimit: caffeineLimit ?? this.caffeineLimit,
    payWithCard: payWithCard ?? this.payWithCard,
    readActivity: readActivity ?? this.readActivity,
  );

  @override
  List<Object?> get props => [
    storeId,
    milk,
    size,
    caffeineLimit,
    payWithCard,
    readActivity,
  ];
}

/// Coffee preferences persisted on the device.
class PreferencesCubit extends Cubit<CoffeePreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static const caffeineLimits = [100, 200, 300, 400];

  String _key(String name) => '${_services.namespace}.prefs.$name';

  static CoffeePreferences _restore(AppServices services) {
    final store = services.preferences;
    final prefix = '${services.namespace}.prefs.';
    const fallback = CoffeePreferences();
    return CoffeePreferences(
      storeId: store.getString('${prefix}store') ?? fallback.storeId,
      milk:
          Milk.values.asNameMap()[store.getString('${prefix}milk')] ??
          fallback.milk,
      size:
          CupSize.values.asNameMap()[store.getString('${prefix}size')] ??
          fallback.size,
      caffeineLimit:
          store.getInt('${prefix}caffeine') ?? fallback.caffeineLimit,
      payWithCard: store.getBool('${prefix}card') ?? fallback.payWithCard,
      readActivity: {...?store.getStringList('${prefix}read')},
    );
  }

  void setStore(String id) {
    _services.preferences.setString(_key('store'), id);
    emit(state.copyWith(storeId: id));
  }

  void setMilk(Milk milk) {
    _services.preferences.setString(_key('milk'), milk.name);
    emit(state.copyWith(milk: milk));
  }

  void setSize(CupSize size) {
    _services.preferences.setString(_key('size'), size.name);
    emit(state.copyWith(size: size));
  }

  void setCaffeineLimit(int limit) {
    _services.preferences.setInt(_key('caffeine'), limit);
    emit(state.copyWith(caffeineLimit: limit));
  }

  void setPayWithCard(bool value) {
    _services.preferences.setBool(_key('card'), value);
    emit(state.copyWith(payWithCard: value));
  }

  void markRead(Iterable<String> ids) {
    final next = {...state.readActivity, ...ids};
    if (next.length == state.readActivity.length) return;
    _services.preferences.setStringList(_key('read'), next.toList());
    emit(state.copyWith(readActivity: next));
  }
}
