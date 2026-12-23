import 'dart:convert';

import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';

class Prefs extends Equatable {
  const Prefs({
    this.isGrid = true,
    this.defaultFilter = PageFilter.enhanced,
    this.suggestDetails = true,
    this.retentionDays = 30,
    this.warnDays = 30,
    this.lockMinutes = 1,
    this.symbol = r'$',
    this.recentSearches = const [],
    this.readNotices = const {},
  });

  factory Prefs.fromJson(Json json) => Prefs(
    isGrid: json['isGrid'] as bool,
    defaultFilter: PageFilter.values.byName(json['defaultFilter'] as String),
    suggestDetails: json['suggestDetails'] as bool,
    retentionDays: json['retentionDays'] as int,
    warnDays: json['warnDays'] as int,
    lockMinutes: json['lockMinutes'] as int,
    symbol: json['symbol'] as String,
    recentSearches: (json['recentSearches'] as List<dynamic>).cast<String>(),
    readNotices: (json['readNotices'] as List<dynamic>).cast<String>().toSet(),
  );

  final bool isGrid;

  /// Applied to every new page.
  final PageFilter defaultFilter;

  /// Fills in title, kind, amount and dates from the text of a scan.
  final bool suggestDetails;

  /// Days a deleted document stays in the bin.
  final int retentionDays;
  final int warnDays;

  /// Minutes the vault stays open.
  final int lockMinutes;
  final String symbol;

  /// Newest first, at most six.
  final List<String> recentSearches;
  final Set<String> readNotices;

  String money(int cents) => Fmt.money(cents / 100, symbol: symbol);

  Json toJson() => {
    'isGrid': isGrid,
    'defaultFilter': defaultFilter.name,
    'suggestDetails': suggestDetails,
    'retentionDays': retentionDays,
    'warnDays': warnDays,
    'lockMinutes': lockMinutes,
    'symbol': symbol,
    'recentSearches': recentSearches,
    'readNotices': readNotices.toList(),
  };

  Prefs copyWith({
    bool? isGrid,
    PageFilter? defaultFilter,
    bool? suggestDetails,
    int? retentionDays,
    int? warnDays,
    int? lockMinutes,
    String? symbol,
    List<String>? recentSearches,
    Set<String>? readNotices,
  }) => Prefs(
    isGrid: isGrid ?? this.isGrid,
    defaultFilter: defaultFilter ?? this.defaultFilter,
    suggestDetails: suggestDetails ?? this.suggestDetails,
    retentionDays: retentionDays ?? this.retentionDays,
    warnDays: warnDays ?? this.warnDays,
    lockMinutes: lockMinutes ?? this.lockMinutes,
    symbol: symbol ?? this.symbol,
    recentSearches: recentSearches ?? this.recentSearches,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    isGrid,
    defaultFilter,
    suggestDetails,
    retentionDays,
    warnDays,
    lockMinutes,
    symbol,
    recentSearches,
    readNotices,
  ];
}

/// Persisted product preferences.
class PrefsCubit extends Cubit<Prefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static Prefs _restore(AppServices services) {
    final stored = services.preferences.getString(
      '${services.namespace}.prefs',
    );
    return stored == null
        ? const Prefs()
        : Prefs.fromJson(jsonDecode(stored) as Json);
  }

  void save(Prefs prefs) {
    emit(prefs);
    _services.preferences.setString(
      '${_services.namespace}.prefs',
      jsonEncode(prefs.toJson()),
    );
  }

  void rememberSearch(String text) {
    final search = text.trim();
    if (search.length < 2) return;
    save(
      state.copyWith(
        recentSearches: [
          search,
          ...state.recentSearches.where(
            (s) => s.toLowerCase() != search.toLowerCase(),
          ),
        ].take(6).toList(),
      ),
    );
  }

  void markRead(Iterable<String> ids) =>
      save(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}

extension PrefsContext on BuildContext {
  /// Rebuilds the caller when preferences change.
  Prefs get prefs => watch<PrefsCubit>().state;
}
