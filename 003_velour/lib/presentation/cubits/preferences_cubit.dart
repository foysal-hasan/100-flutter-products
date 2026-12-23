import 'package:velour/core/core.dart';

class HousePreferences extends Equatable {
  const HousePreferences({
    this.usesInches = false,
    this.hidesSoldOut = false,
    this.idleDays = 45,
    this.read = const {},
  });

  final bool usesInches;

  /// Leaves sold-out pieces out of the shop.
  final bool hidesSoldOut;

  /// Days without wear before a piece counts as forgotten.
  final int idleDays;

  /// Ids of inbox messages already seen.
  final Set<String> read;

  HousePreferences copyWith({
    bool? usesInches,
    bool? hidesSoldOut,
    int? idleDays,
    Set<String>? read,
  }) => HousePreferences(
    usesInches: usesInches ?? this.usesInches,
    hidesSoldOut: hidesSoldOut ?? this.hidesSoldOut,
    idleDays: idleDays ?? this.idleDays,
    read: read ?? this.read,
  );

  String length(int centimetres) => usesInches
      ? '${(centimetres / 2.54).toStringAsFixed(1)} in'
      : '$centimetres cm';

  @override
  List<Object?> get props => [usesInches, hidesSoldOut, idleDays, read];
}

/// Preferences kept on this device.
class PreferencesCubit extends Cubit<HousePreferences> {
  PreferencesCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  String _key(String name) => '${_services.namespace}.$name';

  static HousePreferences _restore(AppServices s) {
    const fallback = HousePreferences();
    final stored = s.preferences;
    return HousePreferences(
      usesInches:
          stored.getBool('${s.namespace}.inches') ?? fallback.usesInches,
      hidesSoldOut:
          stored.getBool('${s.namespace}.hideSoldOut') ?? fallback.hidesSoldOut,
      idleDays: stored.getInt('${s.namespace}.idleDays') ?? fallback.idleDays,
      read: {...?stored.getStringList('${s.namespace}.read')},
    );
  }

  void setInches({required bool usesInches}) {
    _services.preferences.setBool(_key('inches'), usesInches);
    emit(state.copyWith(usesInches: usesInches));
  }

  void setHidesSoldOut({required bool hides}) {
    _services.preferences.setBool(_key('hideSoldOut'), hides);
    emit(state.copyWith(hidesSoldOut: hides));
  }

  void setIdleDays(int days) {
    _services.preferences.setInt(_key('idleDays'), days);
    emit(state.copyWith(idleDays: days));
  }

  void markRead(Iterable<String> ids) {
    final read = {...state.read, ...ids};
    if (read.length == state.read.length) return;
    _services.preferences.setStringList(_key('read'), read.toList());
    emit(state.copyWith(read: read));
  }
}
