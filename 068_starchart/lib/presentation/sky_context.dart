import 'package:starchart/core/core.dart';

import '../domain/constellation.dart';
import '../domain/deep_sky.dart';
import '../domain/events.dart';
import '../domain/observation.dart';
import '../domain/planet.dart';
import '../domain/site.dart';
import '../domain/sky.dart';
import '../domain/sky_settings.dart';
import 'cubits/settings_cubit.dart';

/// Used until the saved sites have loaded.
const fallbackSite = Site(
  id: 'greenwich',
  name: 'Greenwich',
  latitude: 51.48,
  longitude: 0,
  utcOffsetMinutes: 0,
);

extension SkyContext on BuildContext {
  SkySettings get settings => watch<SkySettingsCubit>().state;

  /// Highlight colour that stays readable on light surfaces.
  Color get glow => Theme.of(this).brightness == Brightness.dark
      ? colors.tertiary
      : const Color(0xFF945600);

  /// Secondary information in the brand hue.
  Color get info => Theme.of(this).brightness == Brightness.dark
      ? const Color(0xFFB4BAFB)
      : colors.primary;

  List<Site> get sites => watch<CollectionCubit<Site>>().items;

  /// Rebuilds the caller when the catalogue, site, plan or log changes.
  Sky watchSky() => _sky(settings.siteId, <T extends Entity>() {
    return watch<CollectionCubit<T>>().items;
  });

  Sky readSky() => _sky(
    read<SkySettingsCubit>().state.siteId,
    <T extends Entity>() => read<CollectionCubit<T>>().items,
  );

  Sky _sky(String siteId, List<T> Function<T extends Entity>() of) {
    final sites = of<Site>();
    return Sky(
      now: DateTime.now(),
      site:
          sites.where((s) => s.id == siteId).firstOrNull ??
          sites.firstOrNull ??
          fallbackSite,
      planets: of<Planet>(),
      constellations: of<Constellation>(),
      deepSky: of<DeepSkyObject>(),
      observations: of<Observation>().toList()
        ..sort((a, b) => b.at.compareTo(a.at)),
      plan: of<PlanItem>(),
      showers: of<MeteorShower>(),
      eclipses: of<Eclipse>(),
    );
  }

  /// Removes [item] and offers to restore it. Safe to call before a pop.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = read<CollectionCubit<T>>()..remove(item.id);
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.add(item),
          ),
        ),
      );
  }

  void togglePlan(String targetId) {
    final cubit = read<CollectionCubit<PlanItem>>();
    final item = cubit.byId(targetId);
    if (item == null) {
      cubit.add(PlanItem(id: targetId, addedAt: DateTime.now()));
      toast('Added to your plan');
    } else {
      cubit.remove(targetId);
      toast('Removed from your plan');
    }
  }
}

extension SiteTime on Site {
  /// Clock time at this site, or a dash when it does not happen.
  String clock(DateTime? time) => time == null ? '--' : Fmt.time(local(time));
}
