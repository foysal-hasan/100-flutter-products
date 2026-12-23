import 'dart:convert';

import 'package:recordbox/core/core.dart';

/// Persisted collecting preferences.
class CratePrefs extends Equatable {
  const CratePrefs({
    this.symbol = r'$',
    this.isGrid = true,
    this.cleanEvery = 8,
    this.loanDays = 14,
    this.showValues = true,
    this.dismissed = const {},
  });

  factory CratePrefs.fromJson(Json json) => CratePrefs(
    symbol: json['symbol'] as String,
    isGrid: json['isGrid'] as bool,
    cleanEvery: (json['cleanEvery'] as num).toInt(),
    loanDays: (json['loanDays'] as num).toInt(),
    showValues: json['showValues'] as bool,
    dismissed: (json['dismissed'] as List<dynamic>).cast<String>().toSet(),
  );

  /// Currency sign shown with every amount.
  final String symbol;

  /// Covers in a grid, or a list with details.
  final bool isGrid;

  /// Spins after which a record should be cleaned.
  final int cleanEvery;
  final int loanDays;

  /// Shows estimated values in the crate.
  final bool showValues;
  final Set<String> dismissed;

  Json toJson() => {
    'symbol': symbol,
    'isGrid': isGrid,
    'cleanEvery': cleanEvery,
    'loanDays': loanDays,
    'showValues': showValues,
    'dismissed': dismissed.toList(),
  };

  CratePrefs copyWith({
    String? symbol,
    bool? isGrid,
    int? cleanEvery,
    int? loanDays,
    bool? showValues,
    Set<String>? dismissed,
  }) => CratePrefs(
    symbol: symbol ?? this.symbol,
    isGrid: isGrid ?? this.isGrid,
    cleanEvery: cleanEvery ?? this.cleanEvery,
    loanDays: loanDays ?? this.loanDays,
    showValues: showValues ?? this.showValues,
    dismissed: dismissed ?? this.dismissed,
  );

  @override
  List<Object?> get props => [
    symbol,
    isGrid,
    cleanEvery,
    loanDays,
    showValues,
    dismissed,
  ];
}

class CratePrefsCubit extends Cubit<CratePrefs> {
  CratePrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.cratePrefs';

  static CratePrefs _restore(AppServices services) {
    final stored = services.preferences.getString(_key(services));
    return stored == null
        ? const CratePrefs()
        : CratePrefs.fromJson(jsonDecode(stored) as Json);
  }

  void save(CratePrefs prefs) {
    emit(prefs);
    _services.preferences.setString(
      _key(_services),
      jsonEncode(prefs.toJson()),
    );
  }

  void dismiss(Iterable<String> alerts) =>
      save(state.copyWith(dismissed: {...state.dismissed, ...alerts}));

  void restore(String alert) =>
      save(state.copyWith(dismissed: {...state.dismissed}..remove(alert)));
}
