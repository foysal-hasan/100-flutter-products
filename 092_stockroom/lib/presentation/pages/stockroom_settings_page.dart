import 'package:stockroom/core/core.dart';

import '../../domain/access.dart';
import '../../domain/product.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import 'audit_page.dart';
import 'counts_page.dart';
import 'location_page.dart';
import 'suppliers_page.dart';

class StockroomSettingsPage extends StatelessWidget {
  const StockroomSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PreferencesCubit>();
    final p = cubit.state;
    final locations = context.watch<CollectionCubit<Location>>();
    return SettingsPage(
      appName: 'StockRoom',
      privacy: const [
        'Items, orders and counts are stored on this device while the demo backend is active.',
        'The camera and your contacts are never used.',
        'Stock movements cannot be edited. Corrections are added as new entries with your name.',
      ],
      sections: [
        SettingsSection(
          title: 'Working',
          children: [
            ChoiceSetting<Role>(
              icon: Icons.badge_outlined,
              title: 'Working as',
              values: Role.values,
              selected: p.role,
              labelOf: (r) => r.label,
              detailOf: (r) => r.description,
              onSelected: (r) => cubit.set(p.copyWith(role: r)),
            ),
            ChoiceSetting<String>(
              icon: Icons.place_outlined,
              title: 'Home location',
              values: [for (final l in locations.items) l.id],
              selected: p.homeLocation,
              labelOf: (id) => locations.byId(id)?.name ?? 'Not set',
              onSelected: (id) => cubit.set(p.copyWith(homeLocation: id)),
            ),
            ChoiceSetting<int>(
              icon: Icons.date_range_outlined,
              title: 'Reorder to cover',
              values: const [7, 14, 30, 60],
              selected: p.coverDays,
              labelOf: (d) => '$d days of sales',
              onSelected: (d) => cubit.set(p.copyWith(coverDays: d)),
            ),
            ChoiceSetting<Currency>(
              icon: Icons.payments_outlined,
              title: 'Currency',
              values: Currency.values,
              selected: p.currency,
              labelOf: (c) => '${c.label} (${c.symbol})',
              onSelected: (c) => cubit.set(p.copyWith(currency: c)),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.visibility_off_outlined),
              title: const Text('Blind counts'),
              subtitle: const Text('Hide book stock while counting'),
              value: p.blindCounts,
              onChanged: (v) => cubit.set(p.copyWith(blindCounts: v)),
            ),
          ],
        ),
        const SettingsSection(
          title: 'Manage',
          children: [
            LinkSetting(
              icon: Icons.warehouse_outlined,
              title: 'Locations',
              page: LocationsPage(),
            ),
            LinkSetting(
              icon: Icons.local_shipping_outlined,
              title: 'Suppliers',
              page: SuppliersPage(),
            ),
            LinkSetting(
              icon: Icons.fact_check_outlined,
              title: 'Stock counts',
              page: CountsPage(),
            ),
            LinkSetting(
              icon: Icons.history_rounded,
              title: 'Audit trail',
              page: AuditPage(),
            ),
          ],
        ),
      ],
    );
  }
}
