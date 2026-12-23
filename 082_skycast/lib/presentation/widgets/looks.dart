import 'package:skycast/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/air.dart';
import '../../domain/alerts.dart';
import '../../domain/units.dart';
import '../../domain/weather.dart';

IconData skyIcon(Sky sky, {bool isNight = false}) => switch (sky) {
  Sky.sunny => isNight ? Icons.nightlight_round : Icons.wb_sunny_rounded,
  Sky.partly => isNight ? Icons.nights_stay_rounded : Icons.wb_cloudy_rounded,
  Sky.cloudy => Icons.cloud_rounded,
  Sky.fog => Icons.foggy,
  Sky.rain => Icons.water_drop_rounded,
  Sky.storm => Icons.thunderstorm_rounded,
  Sky.snow => Icons.ac_unit_rounded,
};

/// Colour of a weather icon on a card.
Color skyTone(BuildContext context, Sky sky) => toneOf(context, switch (sky) {
  Sky.sunny => const Color(0xFFD98A04),
  Sky.partly => const Color(0xFF4B83C4),
  Sky.cloudy || Sky.fog => const Color(0xFF64748B),
  Sky.rain => const Color(0xFF2563EB),
  Sky.storm => const Color(0xFF6D4BC4),
  Sky.snow => const Color(0xFF0E8FB3),
});

IconData metricIcon(Metric metric) => switch (metric) {
  Metric.temperature => Icons.thermostat_rounded,
  Metric.feelsLike => Icons.accessibility_new_rounded,
  Metric.rainChance => Icons.umbrella_rounded,
  Metric.rain => Icons.water_drop_rounded,
  Metric.wind => Icons.air_rounded,
  Metric.humidity => Icons.opacity_rounded,
  Metric.uv => Icons.light_mode_rounded,
};

IconData hazardIcon(Hazard hazard) => switch (hazard) {
  Hazard.storm => Icons.thunderstorm_rounded,
  Hazard.heat => Icons.local_fire_department_rounded,
  Hazard.frost => Icons.severe_cold_rounded,
  Hazard.wind => Icons.air_rounded,
  Hazard.rain => Icons.flood_rounded,
  Hazard.snow => Icons.ac_unit_rounded,
  Hazard.uv => Icons.light_mode_rounded,
  Hazard.air => Icons.masks_rounded,
};

IconData activityIcon(ActivityIcon icon) => switch (icon) {
  ActivityIcon.run => Icons.directions_run_rounded,
  ActivityIcon.bike => Icons.directions_bike_rounded,
  ActivityIcon.picnic => Icons.deck_rounded,
  ActivityIcon.stars => Icons.auto_awesome_rounded,
  ActivityIcon.laundry => Icons.dry_cleaning_rounded,
  ActivityIcon.beach => Icons.beach_access_rounded,
  ActivityIcon.hike => Icons.hiking_rounded,
  ActivityIcon.garden => Icons.yard_rounded,
};

Color scoreColor(BuildContext context, int score) =>
    toneOf(context, switch (score) {
      >= 85 => const Color(0xFF15803D),
      >= 65 => const Color(0xFF3F7D20),
      >= 40 => const Color(0xFFB45309),
      _ => const Color(0xFFB91C1C),
    });

Color airColor(AirBand band) => switch (band) {
  AirBand.good => const Color(0xFF22A35A),
  AirBand.moderate => const Color(0xFFD9A404),
  AirBand.sensitive => const Color(0xFFE77A12),
  AirBand.unhealthy => const Color(0xFFDC3B3B),
  AirBand.hazardous => const Color(0xFF8E44AD),
};

/// [color] as a foreground: lightened in dark mode to stay readable.
Color toneOf(BuildContext context, Color color) {
  if (Theme.of(context).brightness == Brightness.light) return color;
  final hsl = HSLColor.fromColor(color);
  return hsl.lightness >= 0.65 ? color : hsl.withLightness(0.68).toColor();
}

/// Rounded tinted square holding an icon.
class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key, this.color, this.size = 44});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = toneOf(context, color ?? context.colors.primary);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, color: tone, size: size * 0.5),
    );
  }
}

extension UndoContext on BuildContext {
  /// Confirms a deletion and offers to take it back.
  void showUndo(String message, VoidCallback onUndo) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            persist: false,
            action: SnackBarAction(label: 'Undo', onPressed: onUndo),
          ),
        );
}
