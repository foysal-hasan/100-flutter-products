import 'package:mindbranch/core/core.dart';

import '../../domain/library.dart';
import '../../domain/map_layout.dart';

class MapPrefs extends Equatable {
  const MapPrefs({
    this.layout = MapLayout.compact,
    this.autoTidy = false,
    this.showGrid = true,
    this.sort = MapSort.recent,
    this.keepDeletedDays = 30,
  });

  /// Arrangement of new maps.
  final MapLayout layout;

  /// Rearranges a map whenever an idea is added.
  final bool autoTidy;
  final bool showGrid;
  final MapSort sort;
  final int keepDeletedDays;

  @override
  List<Object?> get props => [
    layout,
    autoTidy,
    showGrid,
    sort,
    keepDeletedDays,
  ];
}

/// Persisted [MapPrefs].
class PrefsCubit extends Cubit<MapPrefs> {
  PrefsCubit(this._services) : super(_restore(_services));

  final AppServices _services;

  static MapPrefs _restore(AppServices s) {
    final p = s.preferences;
    final n = s.namespace;
    const base = MapPrefs();
    return MapPrefs(
      layout:
          MapLayout.values.asNameMap()[p.getString('$n.layout')] ?? base.layout,
      autoTidy: p.getBool('$n.autoTidy') ?? base.autoTidy,
      showGrid: p.getBool('$n.showGrid') ?? base.showGrid,
      sort: MapSort.values.asNameMap()[p.getString('$n.sort')] ?? base.sort,
      keepDeletedDays: p.getInt('$n.keepDeletedDays') ?? base.keepDeletedDays,
    );
  }

  void setLayout(MapLayout value) => _save('layout', value.name);
  void setAutoTidy(bool value) => _save('autoTidy', value);
  void setShowGrid(bool value) => _save('showGrid', value);
  void setSort(MapSort value) => _save('sort', value.name);
  void setKeepDeletedDays(int value) => _save('keepDeletedDays', value);

  void _save(String name, Object value) {
    final key = '${_services.namespace}.$name';
    switch (value) {
      case final bool v:
        _services.preferences.setBool(key, v);
      case final int v:
        _services.preferences.setInt(key, v);
      default:
        _services.preferences.setString(key, '$value');
    }
    emit(_restore(_services));
  }
}
