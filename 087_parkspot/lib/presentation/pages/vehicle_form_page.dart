import 'package:parkspot/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/session.dart';
import '../../domain/vehicle.dart';
import '../widgets/common.dart';
import '../widgets/vehicle_art.dart';

/// Creates a vehicle, or edits [vehicle] when given.
class VehicleFormPage extends StatefulWidget {
  const VehicleFormPage({super.key, this.vehicle});

  final Vehicle? vehicle;

  @override
  State<VehicleFormPage> createState() => _VehicleFormPageState();
}

class _VehicleFormPageState extends State<VehicleFormPage> {
  static const _colors = [
    0xFF2563EB,
    0xFFB91C1C,
    0xFF15803D,
    0xFFD9480F,
    0xFFF2C230,
    0xFF7F8A99,
    0xFF2A2F3A,
    0xFFE4E8EE,
  ];

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.vehicle?.name);
  late final _plate = TextEditingController(text: widget.vehicle?.plate);
  late VehicleKind _kind = widget.vehicle?.kind ?? VehicleKind.car;
  late int _color = widget.vehicle?.colorValue ?? _colors.first;
  late bool _isElectric = widget.vehicle?.isElectric ?? false;
  late bool _hasBadge = widget.vehicle?.hasBadge ?? false;
  late bool _isDefault = widget.vehicle?.isDefault ?? false;

  @override
  void dispose() {
    _name.dispose();
    _plate.dispose();
    super.dispose();
  }

  Iterable<Vehicle> get _others => context
      .read<CollectionCubit<Vehicle>>()
      .items
      .where((v) => v.id != widget.vehicle?.id);

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Vehicle>>();
    final others = _others.toList();
    final vehicle = Vehicle(
      id: widget.vehicle?.id ?? newId(),
      name: _name.text.trim(),
      plate: normalisePlate(_plate.text),
      kind: _kind,
      colorValue: _color,
      isElectric: _isElectric,
      hasBadge: _hasBadge,
      isDefault: _isDefault || others.isEmpty,
    );
    widget.vehicle == null ? cubit.add(vehicle) : cubit.update(vehicle);
    if (vehicle.isDefault) {
      for (final other in others.where((v) => v.isDefault)) {
        cubit.update(other.asDefault(false));
      }
    }
    context
      ..pop<void>()
      ..toast('${vehicle.name} saved');
  }

  void _remove(Vehicle vehicle) {
    final isBusy =
        context.read<CollectionCubit<ParkingSession>>().items.any(
          (s) => s.isActive && s.plate == vehicle.plate,
        ) ||
        context.read<CollectionCubit<Booking>>().items.any(
          (b) => b.isUpcomingAt(DateTime.now()) && b.plate == vehicle.plate,
        );
    if (isBusy) {
      context.toast('End its session and bookings before removing it');
      return;
    }
    context
      ..removeWithUndo<Vehicle>(vehicle, '${vehicle.name} removed')
      ..pop<void>();
  }

  /// Plates identify sessions and bookings, so a parked or booked vehicle keeps
  /// its plate.
  bool get _isPlateLocked {
    final plate = widget.vehicle?.plate;
    return plate != null &&
        (context.read<CollectionCubit<ParkingSession>>().items.any(
              (s) => s.isActive && s.plate == plate,
            ) ||
            context.read<CollectionCubit<Booking>>().items.any(
              (b) => b.isUpcomingAt(DateTime.now()) && b.plate == plate,
            ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.vehicle == null ? 'New vehicle' : 'Edit vehicle'),
      actions: [
        if (widget.vehicle case final vehicle?)
          IconButton(
            tooltip: 'Remove vehicle',
            onPressed: () => _remove(vehicle),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
      ],
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(18),
            ),
            child: VehicleArt(kind: _kind, color: Color(_color), width: 210),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final color in _colors)
                _Swatch(
                  color: Color(color),
                  isSelected: color == _color,
                  onTap: () => setState(() => _color = color),
                ),
            ],
          ),
          const SizedBox(height: 18),
          ChoiceChips<VehicleKind>(
            values: VehicleKind.values,
            selected: _kind,
            labelOf: (kind) => kind.label,
            onSelected: (kind) => setState(() => _kind = kind),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            validator: Validators.required,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _plate,
            enabled: !_isPlateLocked,
            textCapitalization: TextCapitalization.characters,
            validator: (v) => plateError(v, _others),
            decoration: InputDecoration(
              labelText: 'Plate',
              helperText: _isPlateLocked
                  ? 'Locked while parked or booked'
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Electric'),
            subtitle: const Text('Unlocks charging bays'),
            value: _isElectric,
            onChanged: (v) => setState(() => _isElectric = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Accessibility badge'),
            subtitle: const Text('Unlocks wide bays near the exit'),
            value: _hasBadge,
            onChanged: (v) => setState(() => _hasBadge = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Use by default'),
            value: _isDefault,
            onChanged: (v) => setState(() => _isDefault = v),
          ),
        ],
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: FilledButton(onPressed: _save, child: const Text('Save vehicle')),
    ),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: isSelected,
    label: 'Vehicle colour',
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? context.colors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: context.colors.outlineVariant),
          ),
        ),
      ),
    ),
  );
}
