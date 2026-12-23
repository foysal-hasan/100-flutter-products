import 'dart:convert';

import 'package:unitly/core/core.dart';

import '../../domain/units.dart';

class UnitSettings extends Equatable {
  const UnitSettings({
    this.digits = 6,
    this.isGrouped = true,
    this.prefers = UnitSystem.metric,
    this.savesAutomatically = false,
    this.sizes = const {},
  });

  /// Significant digits of results.
  final int digits;
  final bool isGrouped;

  /// Units of this system come first in lists.
  final UnitSystem prefers;

  /// Adds a changed conversion to the history when its page closes.
  final bool savesAutomatically;

  /// Row index of the user's own size, by chart name.
  final Map<String, int> sizes;

  String format(double value) =>
      formatValue(value, digits: digits, isGrouped: isGrouped);

  /// Preferred units first; the rest keep their usual order.
  List<Unit> ordered(List<Unit> units) => [
    ...units.where((u) => u.system == prefers),
    ...units.where((u) => u.system != prefers),
  ];

  UnitSettings copyWith({
    int? digits,
    bool? isGrouped,
    UnitSystem? prefers,
    bool? savesAutomatically,
    Map<String, int>? sizes,
  }) => UnitSettings(
    digits: digits ?? this.digits,
    isGrouped: isGrouped ?? this.isGrouped,
    prefers: prefers ?? this.prefers,
    savesAutomatically: savesAutomatically ?? this.savesAutomatically,
    sizes: sizes ?? this.sizes,
  );

  @override
  List<Object?> get props => [
    digits,
    isGrouped,
    prefers,
    savesAutomatically,
    sizes,
  ];
}

/// Persisted display and behaviour preferences.
class SettingsCubit extends Cubit<UnitSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.settings';

  static UnitSettings _restore(AppServices services) {
    final stored = services.preferences.getString(_key(services));
    if (stored == null) return const UnitSettings();
    final json = jsonDecode(stored) as Json;
    return UnitSettings(
      digits: json['digits'] as int,
      isGrouped: json['isGrouped'] as bool,
      prefers: UnitSystem.values.byName(json['prefers'] as String),
      savesAutomatically: json['savesAutomatically'] as bool,
      sizes: (json['sizes'] as Json).cast<String, int>(),
    );
  }

  void save(UnitSettings next) {
    _services.preferences.setString(
      _key(_services),
      jsonEncode({
        'digits': next.digits,
        'isGrouped': next.isGrouped,
        'prefers': next.prefers.name,
        'savesAutomatically': next.savesAutomatically,
        'sizes': next.sizes,
      }),
    );
    emit(next);
  }
}
