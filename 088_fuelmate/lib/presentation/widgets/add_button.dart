import 'package:fuelmate/core/core.dart';

import '../../domain/costs.dart';
import '../../domain/vehicle.dart';
import '../pages/expense_form_page.dart';
import '../pages/fill_form_page.dart';
import '../pages/record_form_page.dart';
import '../pages/trip_form_page.dart';
import 'common.dart';

/// Floating button that asks what to log.
class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.vehicle, required this.heroTag});

  final Vehicle vehicle;
  final String heroTag;

  Future<void> _choose(BuildContext context, Vehicle vehicle) async {
    final page = await context.sheet<Widget>(
      (_) => _AddSheet(vehicle: vehicle),
    );
    if (page != null && context.mounted) context.push<void>(page);
  }

  @override
  Widget build(BuildContext context) => FloatingActionButton.extended(
    heroTag: heroTag,
    backgroundColor: context.colors.primary,
    foregroundColor: context.colors.onPrimary,
    onPressed: () => _choose(context, vehicle),
    icon: const Icon(Icons.add_rounded),
    label: const Text('Log'),
  );
}

class _AddSheet extends StatelessWidget {
  const _AddSheet({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    final id = vehicle.id;
    final isElectric = vehicle.fuel.isElectric;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Log for ${vehicle.name}', style: context.text.titleLarge),
        const SizedBox(height: 8),
        for (final (icon, color, title, subtitle, page)
            in <(IconData, Color, String, String, Widget)>[
              (
                isElectric
                    ? Icons.ev_station_rounded
                    : Icons.local_gas_station_rounded,
                categoryColor(CostCategory.fuel),
                isElectric ? 'Charge' : 'Fill-up',
                'Amount, price and odometer',
                FillFormPage(vehicle: vehicle),
              ),
              (
                Icons.receipt_rounded,
                categoryColor(CostCategory.parking),
                'Expense',
                'Insurance, tolls, parking and more',
                ExpenseFormPage(vehicleId: id),
              ),
              (
                Icons.build_rounded,
                categoryColor(CostCategory.service),
                'Service visit',
                'Maintenance or a repair',
                RecordFormPage(vehicleId: id),
              ),
              (
                Icons.route_rounded,
                const Color(0xFF52525B),
                'Trip',
                'Distance and purpose, for claims',
                TripFormPage(vehicleId: id),
              ),
            ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: IconBadge(icon: icon, color: color),
            title: Text(title),
            subtitle: Text(subtitle),
            onTap: () => context.pop(page),
          ),
      ],
    );
  }
}
