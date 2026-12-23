import 'dart:convert';

import 'package:petpals/core/core.dart';

import '../../domain/pet.dart';

enum WeightUnit {
  kg('kg', 1),
  lb('lb', 2.20462);

  const WeightUnit(this.label, this.perKilo);

  final String label;
  final double perKilo;

  String format(double kilos) =>
      '${(kilos * perKilo).toStringAsFixed(1)} $label';
}

class PetSettings extends Equatable {
  const PetSettings({
    this.unit = WeightUnit.kg,
    this.remindDays = 3,
    this.alertRadiusKm = 5,
    this.hideMisfits = false,
    this.defaultSort = PetSort.match,
    this.readNotices = const {},
  });

  factory PetSettings.fromJson(Json j) => PetSettings(
    unit: WeightUnit.values.asNameMap()[j['unit']] ?? WeightUnit.kg,
    remindDays: (j['remindDays'] as num? ?? 3).toInt(),
    alertRadiusKm: (j['alertRadiusKm'] as num? ?? 5).toInt(),
    hideMisfits: j['hideMisfits'] as bool? ?? false,
    defaultSort: PetSort.values.asNameMap()[j['defaultSort']] ?? PetSort.match,
    readNotices: {...(j['readNotices'] as List<dynamic>? ?? []).cast<String>()},
  );

  final WeightUnit unit;

  /// How many days ahead care shows up in the inbox.
  final int remindDays;
  final int alertRadiusKm;

  /// Leaves out pets a shelter would not place in this home.
  final bool hideMisfits;
  final PetSort defaultSort;
  final Set<String> readNotices;

  Json toJson() => {
    'unit': unit.name,
    'remindDays': remindDays,
    'alertRadiusKm': alertRadiusKm,
    'hideMisfits': hideMisfits,
    'defaultSort': defaultSort.name,
    'readNotices': readNotices.toList(),
  };

  PetSettings copyWith({
    WeightUnit? unit,
    int? remindDays,
    int? alertRadiusKm,
    bool? hideMisfits,
    PetSort? defaultSort,
    Set<String>? readNotices,
  }) => PetSettings(
    unit: unit ?? this.unit,
    remindDays: remindDays ?? this.remindDays,
    alertRadiusKm: alertRadiusKm ?? this.alertRadiusKm,
    hideMisfits: hideMisfits ?? this.hideMisfits,
    defaultSort: defaultSort ?? this.defaultSort,
    readNotices: readNotices ?? this.readNotices,
  );

  @override
  List<Object?> get props => [
    unit,
    remindDays,
    alertRadiusKm,
    hideMisfits,
    defaultSort,
    readNotices,
  ];
}

/// Product preferences, stored on the device.
class SettingsCubit extends Cubit<PetSettings> {
  SettingsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static String _key(AppServices s) => '${s.namespace}.settings';

  static PetSettings _restore(AppServices s) {
    final stored = s.preferences.getString(_key(s));
    return stored == null
        ? const PetSettings()
        : PetSettings.fromJson(jsonDecode(stored) as Json);
  }

  void save(PetSettings next) {
    _services.preferences.setString(_key(_services), jsonEncode(next.toJson()));
    emit(next);
  }

  void markRead(Iterable<String> ids) =>
      save(state.copyWith(readNotices: {...state.readNotices, ...ids}));
}
