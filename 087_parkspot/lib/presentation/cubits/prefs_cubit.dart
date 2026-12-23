import 'dart:convert';

import 'package:parkspot/core/core.dart';

class Prefs extends Equatable {
  const Prefs({
    this.useMiles = false,
    this.remindMinutes = 15,
    this.walletFirst = true,
    this.autoTopUp = false,
    this.savedLots = const {'linden'},
    this.readNotices = const {},
  });

  factory Prefs.fromJson(Json json) => Prefs(
    useMiles: json['useMiles'] as bool,
    remindMinutes: json['remindMinutes'] as int,
    walletFirst: json['walletFirst'] as bool,
    autoTopUp: json['autoTopUp'] as bool,
    savedLots: (json['savedLots'] as List<dynamic>).cast<String>().toSet(),
    readNotices: (json['readNotices'] as List<dynamic>).cast<String>().toSet(),
  );

  final bool useMiles;

  /// How long before the planned end a session shows up in the inbox.
  final int remindMinutes;
  final bool walletFirst;

  /// Refills the wallet from the default card when it cannot cover a payment.
  final bool autoTopUp;
  final Set<String> savedLots;
  final Set<String> readNotices;

  String distance(double metres) {
    if (useMiles) return '${(metres / 1609.34).toStringAsFixed(1)} mi';
    return metres < 1000
        ? '${(metres / 10).round() * 10} m'
        : '${(metres / 1000).toStringAsFixed(1)} km';
  }

  Json toJson() => {
    'useMiles': useMiles,
    'remindMinutes': remindMinutes,
    'walletFirst': walletFirst,
    'autoTopUp': autoTopUp,
    'savedLots': savedLots.toList(),
    'readNotices': readNotices.toList(),
  };

  Prefs copyWith({
    bool? useMiles,
    int? remindMinutes,
    bool? walletFirst,
    bool? autoTopUp,
    Set<String>? savedLots,
    Set<String>? readNotices,
  }) => Prefs(
    useMiles: useMiles ?? this.useMiles,
    remindMinutes: remindMinutes ?? this.remindMinutes,
    walletFirst: walletFirst ?? this.walletFirst,
    autoTopUp: autoTopUp ?? this.autoTopUp,
    savedLots: savedLots ?? this.savedLots,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    useMiles,
    remindMinutes,
    walletFirst,
    autoTopUp,
    savedLots,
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

  void toggleSaved(String lotId) => save(
    state.copyWith(
      savedLots: state.savedLots.contains(lotId)
          ? ({...state.savedLots}..remove(lotId))
          : {...state.savedLots, lotId},
    ),
  );

  void markRead(Iterable<String> ids) =>
      save(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}

extension PrefsContext on BuildContext {
  /// Rebuilds the caller when preferences change.
  Prefs get prefs => watch<PrefsCubit>().state;
}
