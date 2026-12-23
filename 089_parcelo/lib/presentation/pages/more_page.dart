import 'package:parcelo/core/core.dart';

import '../../domain/address.dart';
import '../../domain/carrier.dart';
import '../../domain/claim.dart';
import '../widgets/common.dart';
import 'addresses_page.dart';
import 'archive_page.dart';
import 'carrier_page.dart';
import 'claims_page.dart';
import 'settings_page.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    final home = context
        .watch<CollectionCubit<Address>>()
        .items
        .where((a) => a.isHome)
        .firstOrNull;
    final open = context
        .watch<CollectionCubit<Claim>>()
        .items
        .where((c) => c.status.isOpen)
        .length;
    void go(Widget page) => context.push<void>(page);
    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          if (user != null)
            AppCard(
              onTap: () => go(const ProductSettingsPage()),
              child: Row(
                children: [
                  Avatar(user.name, size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: context.text.titleLarge),
                        Text(
                          home == null
                              ? 'No home address yet'
                              : '${home.street}, ${home.town}',
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                for (final (i, (icon, title, subtitle, page)) in [
                  (
                    Icons.contacts_outlined,
                    'Address book',
                    'People and shops you send to',
                    const AddressesPage() as Widget,
                  ),
                  (
                    Icons.report_outlined,
                    'Claims',
                    open == 0 ? 'Lost, damaged or late' : '$open in progress',
                    const ClaimsPage(),
                  ),
                  (
                    Icons.archive_outlined,
                    'Archive',
                    'Finished parcels',
                    const ArchivePage(),
                  ),
                  (
                    Icons.settings_outlined,
                    'Settings',
                    'Archive, updates, currency, account',
                    const ProductSettingsPage(),
                  ),
                ].indexed) ...[
                  if (i > 0) const Divider(indent: 56),
                  ListTile(
                    leading: Icon(icon, color: context.colors.primary),
                    title: Text(title),
                    subtitle: Text(subtitle),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => go(page),
                  ),
                ],
              ],
            ),
          ),
          const SectionHeader('Carriers'),
          Card(
            child: Column(
              children: [
                for (final (i, carrier) in Carrier.values.indexed) ...[
                  if (i > 0) const Divider(indent: 66),
                  ListTile(
                    leading: CarrierMark(carrier, size: 36),
                    title: Text(carrier.label),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => go(CarrierPage(carrier: carrier)),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
