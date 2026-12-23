import 'package:amora/core/core.dart';

import '../../domain/deck.dart';
import '../../domain/profile.dart';

class AmoraSettings extends Equatable {
  const AmoraSettings({
    this.preferences = const Preferences(),
    this.isMetric = true,
    this.guardsMessages = true,
    this.suggestsOpeners = true,
  });

  /// Who appears in Discover.
  final Preferences preferences;
  final bool isMetric;

  /// Warns about money, links and contact details in chats.
  final bool guardsMessages;
  final bool suggestsOpeners;

  @override
  List<Object?> get props => [
    preferences,
    isMetric,
    guardsMessages,
    suggestsOpeners,
  ];
}

/// Discovery filters and app preferences stored on this device.
class AmoraSettingsCubit extends Cubit<AmoraSettings> {
  AmoraSettingsCubit(this._services) : super(_read(_services));

  final AppServices _services;

  static AmoraSettings _read(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    const fallback = Preferences();
    Set<T> names<T extends Enum>(String key, List<T> values, Set<T> all) =>
        switch (p.getStringList('$n.$key')) {
          null => all,
          final stored => {
            for (final value in values)
              if (stored.contains(value.name)) value,
          },
        };
    return AmoraSettings(
      preferences: Preferences(
        minAge: p.getInt('$n.minAge') ?? fallback.minAge,
        maxAge: p.getInt('$n.maxAge') ?? fallback.maxAge,
        maxDistanceKm: p.getInt('$n.maxDistance') ?? fallback.maxDistanceKm,
        genders: names('genders', Gender.values, fallback.genders),
        intentions: names('intentions', Intention.values, fallback.intentions),
        needsSharedInterest: p.getBool('$n.sharedInterest') ?? false,
        onlyVerified: p.getBool('$n.onlyVerified') ?? false,
      ),
      isMetric: p.getBool('$n.isMetric') ?? true,
      guardsMessages: p.getBool('$n.guardsMessages') ?? true,
      suggestsOpeners: p.getBool('$n.suggestsOpeners') ?? true,
    );
  }

  void setPreferences(Preferences value) => _save(() {
    final p = _services.preferences;
    p
      ..setInt(_key('minAge'), value.minAge)
      ..setInt(_key('maxAge'), value.maxAge)
      ..setInt(_key('maxDistance'), value.maxDistanceKm)
      ..setStringList(_key('genders'), [for (final g in value.genders) g.name])
      ..setStringList(_key('intentions'), [
        for (final i in value.intentions) i.name,
      ])
      ..setBool(_key('sharedInterest'), value.needsSharedInterest)
      ..setBool(_key('onlyVerified'), value.onlyVerified);
  });

  void setMetric({required bool on}) =>
      _save(() => _services.preferences.setBool(_key('isMetric'), on));

  void setGuardsMessages({required bool on}) =>
      _save(() => _services.preferences.setBool(_key('guardsMessages'), on));

  void setSuggestsOpeners({required bool on}) =>
      _save(() => _services.preferences.setBool(_key('suggestsOpeners'), on));

  String _key(String name) => '${_services.namespace}.$name';

  /// Preferences update their in-memory copy synchronously.
  void _save(void Function() write) {
    write();
    emit(_read(_services));
  }
}
