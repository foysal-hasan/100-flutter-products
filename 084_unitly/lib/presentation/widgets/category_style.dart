import 'package:unitly/core/core.dart';

import '../../domain/catalog.dart';
import '../../domain/units.dart';

extension CategoryStyle on UnitCategory {
  IconData get icon => switch (this) {
    UnitCategory.length => Icons.straighten_rounded,
    UnitCategory.mass => Icons.scale_rounded,
    UnitCategory.temperature => Icons.thermostat_rounded,
    UnitCategory.area => Icons.crop_square_rounded,
    UnitCategory.volume => Icons.water_drop_rounded,
    UnitCategory.speed => Icons.speed_rounded,
    UnitCategory.time => Icons.schedule_rounded,
    UnitCategory.data => Icons.storage_rounded,
    UnitCategory.energy => Icons.bolt_rounded,
    UnitCategory.pressure => Icons.compress_rounded,
    UnitCategory.power => Icons.electric_bolt_rounded,
    UnitCategory.force => Icons.fitness_center_rounded,
    UnitCategory.angle => Icons.architecture_rounded,
    UnitCategory.fuel => Icons.local_gas_station_rounded,
    UnitCategory.count => Icons.grid_view_rounded,
  };

  Color get tone =>
      HSLColor.fromAHSL(1, (168 + index * 36) % 360, 0.55, 0.38).toColor();
}

/// Rounded solid square holding a category icon.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge(this.category, {super.key, this.size = 40});

  final UnitCategory category;
  final double size;

  @override
  Widget build(BuildContext context) =>
      IconSquare(category.icon, color: category.tone, size: size);
}

class IconSquare extends StatelessWidget {
  const IconSquare(this.icon, {super.key, this.color, this.size = 40});

  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color ?? const Color(0xFF0F766E),
      borderRadius: BorderRadius.circular(size * 0.28),
    ),
    child: Icon(icon, color: Colors.white, size: size * 0.52),
  );
}

extension UnitlyContext on BuildContext {
  /// Built-in and custom units, updated when the user changes theirs.
  Catalog watchCatalog() => Catalog(watch<CollectionCubit<CustomUnit>>().items);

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
