import 'package:parcelo/core/core.dart';

import '../../domain/carrier.dart';
import '../../domain/shipment.dart';

/// Lifts dark tones so they stay readable on dark surfaces.
Color readable(BuildContext context, Color color) =>
    Theme.of(context).brightness == Brightness.dark
    ? Color.lerp(color, Colors.white, 0.42)!
    : color;

/// Amber text that passes contrast on cream.
const amberInk = Color(0xFFA35200);

Color statusColor(BuildContext context, Shipment shipment) {
  if (shipment.isDelivered) return readable(context, const Color(0xFF0F766E));
  if (shipment.status == ShipmentStatus.returned) {
    return context.colors.onSurfaceVariant;
  }
  if (shipment.isLate(DateTime.now()) ||
      shipment.status == ShipmentStatus.attempted) {
    return context.colors.error;
  }
  return readable(context, amberInk);
}

extension UndoContext on BuildContext {
  /// Deletes [item] and offers to put it back.
  void removeWithUndo<T extends Entity>(T item, String message) {
    final cubit = read<CollectionCubit<T>>()..remove(item.id);
    undoable(message, () => cubit.add(item));
  }

  void undoable(String message, VoidCallback onUndo) =>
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

/// Label on the left, value on the right.
class FactRow extends StatelessWidget {
  const FactRow(this.label, this.value, {super.key, this.isStrong = false});

  final String label;
  final String value;
  final bool isStrong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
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

/// Bordered group of [FactRow]s.
class FactCard extends StatelessWidget {
  const FactCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Column(children: children),
  );
}

/// Coloured square with the carrier's initials.
class CarrierMark extends StatelessWidget {
  const CarrierMark(this.carrier, {super.key, this.size = 40});

  final Carrier carrier;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: carrier.label,
    excludeSemantics: true,
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color(carrier.colorValue),
        borderRadius: BorderRadius.circular(size * 0.22),
      ),
      child: carrier == Carrier.other
          ? Icon(
              Icons.inventory_2_rounded,
              color: Colors.white,
              size: size * 0.5,
            )
          : Text(
              carrier.label[0],
              style: context.text.titleLarge?.copyWith(
                color: Colors.white,
                fontSize: size * 0.5,
                height: 1,
              ),
            ),
    ),
  );
}
