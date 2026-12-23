import 'package:timesheet_pro/core/core.dart';

import '../../domain/time_entry.dart';

class WorkPrefs extends Equatable {
  const WorkPrefs({
    this.currency = r'$',
    this.rounding = Rounding.none,
    this.weeklyTarget = 35,
    this.taxPercent = 20,
    this.weekStart = DateTime.monday,
    this.workStart = 9,
  });

  static const currencies = [r'$', '€', '£', '¥', 'CHF '];

  final String currency;

  /// Applied to each billable entry when money is calculated.
  final Rounding rounding;

  /// Hours per week.
  final int weeklyTarget;

  /// Proposed on new invoices.
  final int taxPercent;
  final int weekStart;

  /// Hour at which the first manual entry of a day begins.
  final int workStart;

  @override
  List<Object?> get props => [
    currency,
    rounding,
    weeklyTarget,
    taxPercent,
    weekStart,
    workStart,
  ];
}

/// Persisted [WorkPrefs].
class PrefsCubit extends Cubit<WorkPrefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static WorkPrefs _restore(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    const base = WorkPrefs();
    return WorkPrefs(
      currency: p.getString('$n.currency') ?? base.currency,
      rounding:
          Rounding.values.asNameMap()[p.getString('$n.rounding')] ??
          base.rounding,
      weeklyTarget: p.getInt('$n.weeklyTarget') ?? base.weeklyTarget,
      taxPercent: p.getInt('$n.taxPercent') ?? base.taxPercent,
      weekStart: p.getInt('$n.weekStart') ?? base.weekStart,
      workStart: p.getInt('$n.workStart') ?? base.workStart,
    );
  }

  void setCurrency(String value) => _saveText('currency', value);
  void setRounding(Rounding value) => _saveText('rounding', value.name);
  void setWeeklyTarget(int value) => _saveInt('weeklyTarget', value);
  void setTaxPercent(int value) => _saveInt('taxPercent', value);
  void setWeekStart(int value) => _saveInt('weekStart', value);
  void setWorkStart(int value) => _saveInt('workStart', value);

  void _saveText(String key, String value) {
    _services.preferences.setString('${_services.namespace}.$key', value);
    emit(_restore(_services));
  }

  void _saveInt(String key, int value) {
    _services.preferences.setInt('${_services.namespace}.$key', value);
    emit(_restore(_services));
  }
}
