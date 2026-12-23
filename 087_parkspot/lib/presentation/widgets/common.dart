import 'package:parkspot/core/core.dart';

import '../../domain/vehicle.dart';

const freeColor = Color(0xFF15803D);
const warnColor = Color(0xFFB45309);

/// Turns green and amber into tones that stay readable on dark surfaces.
Color readable(BuildContext context, Color color) =>
    Theme.of(context).brightness == Brightness.dark
    ? Color.lerp(color, Colors.white, 0.42)!
    : color;

extension UndoContext on BuildContext {
  /// Deletes [item] and offers to put it back.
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
}

/// Label on the left, value on the right.
class FactRow extends StatelessWidget {
  const FactRow(this.label, this.value, {super.key, this.isStrong = false});

  final String label;
  final String value;
  final bool isStrong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: isStrong
              ? context.text.titleMedium
              : TextStyle(color: context.colors.onSurfaceVariant),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: isStrong
                ? context.text.titleMedium
                : context.text.titleSmall,
          ),
        ),
      ],
    ),
  );
}

/// Registration plate.
class PlateTag extends StatelessWidget {
  const PlateTag(this.plate, {super.key});

  final String plate;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: context.colors.tertiary,
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: const Color(0xFF14151A), width: 1.2),
    ),
    child: Text(
      plate,
      style: context.text.labelLarge?.copyWith(
        color: const Color(0xFF14151A),
        letterSpacing: 1,
      ),
    ),
  );
}

/// Single-choice vehicle list used when parking, booking and buying passes.
class VehicleChoice extends StatelessWidget {
  const VehicleChoice({
    super.key,
    required this.vehicles,
    required this.selected,
    required this.onSelected,
  });

  final List<Vehicle> vehicles;
  final Vehicle? selected;
  final ValueChanged<Vehicle> onSelected;

  @override
  Widget build(BuildContext context) => Card(
    child: Column(
      children: [
        for (final (i, vehicle) in vehicles.indexed) ...[
          if (i > 0) const Divider(indent: 56),
          ListTile(
            leading: Icon(
              vehicleIcon(vehicle.kind),
              color: Color(vehicle.colorValue),
            ),
            title: Text(vehicle.name),
            subtitle: Text(vehicle.plate),
            trailing: Icon(
              vehicle.id == selected?.id
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: context.colors.primary,
            ),
            onTap: () => onSelected(vehicle),
          ),
        ],
      ],
    ),
  );
}

IconData vehicleIcon(VehicleKind kind) => switch (kind) {
  VehicleKind.car => Icons.directions_car_rounded,
  VehicleKind.estate => Icons.airport_shuttle_rounded,
  VehicleKind.van => Icons.local_shipping_rounded,
  VehicleKind.motorcycle => Icons.two_wheeler_rounded,
};

/// Default vehicle first, then by name.
List<Vehicle> sortedVehicles(List<Vehicle> vehicles) =>
    [...vehicles]..sort((a, b) {
      if (a.isDefault != b.isDefault) return a.isDefault ? -1 : 1;
      return a.name.compareTo(b.name);
    });
