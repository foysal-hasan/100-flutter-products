import 'package:solemate/core/core.dart';

import '../../domain/address.dart';
import 'address_form_page.dart';

/// Address book. As a picker it pops with the tapped [Address].
class AddressesPage extends StatelessWidget {
  const AddressesPage({super.key, this.isPicker = false});

  final bool isPicker;

  Future<void> _delete(BuildContext context, Address address) async {
    final addresses = context.read<CollectionCubit<Address>>();
    final messenger = ScaffoldMessenger.of(context);
    if (!await addresses.remove(address.id)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${address.label} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => addresses.add(address),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(isPicker ? 'Choose an address' : 'Addresses')),
    body: CollectionView<Address>(
      empty: const EmptyState(
        icon: Icons.location_on_outlined,
        title: 'No addresses yet',
        message: 'Save one now and checkout takes a single tap.',
      ),
      builder: (context, addresses) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: addresses.length,
        separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
        itemBuilder: (context, index) {
          final address = addresses[index];
          void edit() => context.push<void>(AddressFormPage(existing: address));
          return AppCard(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 14),
            onTap: isPicker ? () => context.pop(address) : edit,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        spacing: Gap.sm,
                        children: [
                          Flexible(
                            child: Text(
                              address.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleMedium,
                            ),
                          ),
                          if (address.isDefault) const Pill('Default'),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(address.recipient, style: context.text.bodyMedium),
                      Text(
                        address.oneLine,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<VoidCallback>(
                  tooltip: 'Address options',
                  onSelected: (action) => action(),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: edit, child: const Text('Edit')),
                    PopupMenuItem(
                      value: () => _delete(context, address),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton(
        onPressed: () => context.push<void>(const AddressFormPage()),
        child: const Text('Add address'),
      ),
    ),
  );
}
