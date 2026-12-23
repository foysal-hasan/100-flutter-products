import 'package:currencygo/core/core.dart';

class TravelSettings extends Equatable {
  const TravelSettings({
    this.home = 'USD',
    this.includeFees = false,
    this.optionId = 'nomad',
    this.budgetAlert = 80,
  });

  /// Currency used for trip totals and comparisons.
  final String home;

  /// Adds the fees of [optionId] to converter results.
  final bool includeFees;

  /// Usual way to pay.
  final String optionId;

  /// Percentage of the trip budget that turns the budget amber.
  final int budgetAlert;

  TravelSettings copyWith({
    String? home,
    bool? includeFees,
    String? optionId,
    int? budgetAlert,
  }) => TravelSettings(
    home: home ?? this.home,
    includeFees: includeFees ?? this.includeFees,
    optionId: optionId ?? this.optionId,
    budgetAlert: budgetAlert ?? this.budgetAlert,
  );

  @override
  List<Object?> get props => [home, includeFees, optionId, budgetAlert];
}

/// Persisted travel preferences.
class SettingsCubit extends Cubit<TravelSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static TravelSettings _restore(AppServices services) {
    final p = services.preferences;
    final n = services.namespace;
    const fallback = TravelSettings();
    return TravelSettings(
      home: p.getString('$n.home') ?? fallback.home,
      includeFees: p.getBool('$n.includeFees') ?? fallback.includeFees,
      optionId: p.getString('$n.optionId') ?? fallback.optionId,
      budgetAlert: p.getInt('$n.budgetAlert') ?? fallback.budgetAlert,
    );
  }

  void change(TravelSettings next) {
    emit(next);
    final n = _services.namespace;
    _services.preferences
      ..setString('$n.home', next.home)
      ..setBool('$n.includeFees', next.includeFees)
      ..setString('$n.optionId', next.optionId)
      ..setInt('$n.budgetAlert', next.budgetAlert);
  }
}
