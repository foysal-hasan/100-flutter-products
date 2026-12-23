import 'package:calcify/core/core.dart';

import '../../domain/number_style.dart';

class CalcSettings extends Equatable {
  const CalcSettings({
    this.style = const NumberStyle(),
    this.degrees = true,
    this.currency = r'$',
    this.keepDays = 0,
    this.hasHaptics = true,
  });

  final NumberStyle style;

  /// Angles in degrees rather than radians.
  final bool degrees;
  final String currency;

  /// Days of history to keep; 0 keeps everything.
  final int keepDays;
  final bool hasHaptics;

  String money(int cents) => Fmt.money(cents / 100, symbol: currency);

  CalcSettings copyWith({
    NumberStyle? style,
    bool? degrees,
    String? currency,
    int? keepDays,
    bool? hasHaptics,
  }) => CalcSettings(
    style: style ?? this.style,
    degrees: degrees ?? this.degrees,
    currency: currency ?? this.currency,
    keepDays: keepDays ?? this.keepDays,
    hasHaptics: hasHaptics ?? this.hasHaptics,
  );

  @override
  List<Object?> get props => [style, degrees, currency, keepDays, hasHaptics];
}

/// Persisted calculator preferences.
class SettingsCubit extends Cubit<CalcSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static CalcSettings _restore(AppServices services) {
    final store = services.preferences;
    final n = services.namespace;
    return CalcSettings(
      style: NumberStyle(
        decimals: store.getInt('$n.decimals'),
        isGrouped: store.getBool('$n.grouped') ?? true,
      ),
      degrees: store.getBool('$n.degrees') ?? true,
      currency: store.getString('$n.currency') ?? r'$',
      keepDays: store.getInt('$n.keepDays') ?? 0,
      hasHaptics: store.getBool('$n.haptics') ?? true,
    );
  }

  void save(CalcSettings next) {
    final n = _services.namespace;
    final store = _services.preferences
      ..setBool('$n.grouped', next.style.isGrouped)
      ..setBool('$n.degrees', next.degrees)
      ..setString('$n.currency', next.currency)
      ..setInt('$n.keepDays', next.keepDays)
      ..setBool('$n.haptics', next.hasHaptics);
    final decimals = next.style.decimals;
    decimals == null
        ? store.remove('$n.decimals')
        : store.setInt('$n.decimals', decimals);
    emit(next);
  }

  void toggleAngle() => save(state.copyWith(degrees: !state.degrees));
}
