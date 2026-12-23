import 'package:tickerly/core/core.dart';

class Preferences extends Equatable {
  const Preferences({
    this.livePrices = true,
    this.candles = false,
    this.showAverage = false,
    this.confirmOrders = true,
    this.startingCash = 25000,
  });

  /// Moves prices every few seconds. Off freezes the market.
  final bool livePrices;

  /// Draws candles instead of a line.
  final bool candles;

  /// Draws the 20-session average.
  final bool showAverage;

  /// Shows a summary before an order is sent.
  final bool confirmOrders;

  /// Virtual cash the account began with.
  final double startingCash;

  @override
  List<Object?> get props => [
    livePrices,
    candles,
    showAverage,
    confirmOrders,
    startingCash,
  ];
}

class PreferencesCubit extends Cubit<Preferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Preferences _restore(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    return Preferences(
      livePrices: p.getBool('$n.livePrices') ?? true,
      candles: p.getBool('$n.candles') ?? false,
      showAverage: p.getBool('$n.average') ?? false,
      confirmOrders: p.getBool('$n.confirmOrders') ?? true,
      startingCash: p.getDouble('$n.startingCash') ?? 25000,
    );
  }

  void set({
    bool? livePrices,
    bool? candles,
    bool? showAverage,
    bool? confirmOrders,
    double? startingCash,
  }) {
    final next = Preferences(
      livePrices: livePrices ?? state.livePrices,
      candles: candles ?? state.candles,
      showAverage: showAverage ?? state.showAverage,
      confirmOrders: confirmOrders ?? state.confirmOrders,
      startingCash: startingCash ?? state.startingCash,
    );
    final n = _services.namespace;
    _services.preferences
      ..setBool('$n.livePrices', next.livePrices)
      ..setBool('$n.candles', next.candles)
      ..setBool('$n.average', next.showAverage)
      ..setBool('$n.confirmOrders', next.confirmOrders)
      ..setDouble('$n.startingCash', next.startingCash);
    emit(next);
  }
}

/// When the activity feed was last opened.
class ActivitySeenCubit extends Cubit<DateTime> {
  ActivitySeenCubit(this._services)
    : super(
        DateTime.tryParse(
              _services.preferences.getString(_key(_services)) ?? '',
            ) ??
            DateTime.now().subtract(const Duration(days: 7)),
      );

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.activitySeen';

  void markSeen() {
    final now = DateTime.now();
    _services.preferences.setString(_key(_services), now.toIso8601String());
    emit(now);
  }
}
