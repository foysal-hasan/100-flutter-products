import 'package:forkful/core/core.dart';

import '../../domain/address.dart';
import '../actions.dart';
import '../widgets/checkout_pickers.dart';
import 'address_form_page.dart';

class AddressesPage extends StatelessWidget {
  const AddressesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Addresses')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.push<void>(const AddressFormPage()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New address'),
    ),
    body: CollectionView<Address>(
      empty: const EmptyState(
        icon: Icons.place_outlined,
        title: 'No addresses yet',
        message: 'Add one so riders know where to go.',
      ),
      builder: (context, addresses) => ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
        itemCount: addresses.length,
        separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
        itemBuilder: (context, i) => _AddressCard(addresses[i]),
      ),
    ),
  );
}

class _AddressCard extends StatelessWidget {
  const _AddressCard(this.address);

  final Address address;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
      onTap: address.isDefault
          ? null
          : () => context.makeDefaultAddress(address),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Gap.md,
        children: [
          Icon(addressIcon(address.kind), color: context.colors.primary),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [
                Text(address.label, style: context.text.titleMedium),
                Text(address.oneLine, style: context.text.bodyMedium),
                if (address.instructions.isNotEmpty)
                  Text(address.instructions, style: muted),
                const SizedBox(height: 4),
                address.isDefault
                    ? const Pill(
                        'Delivering here',
                        icon: Icons.check_circle_rounded,
                      )
                    : Text('Tap to deliver here', style: muted),
              ],
            ),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'Options for ${address.label}',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () =>
                    context.push<void>(AddressFormPage(existing: address)),
                child: const Text('Edit'),
              ),
              PopupMenuItem(
                value: () =>
                    context.removeWithUndo<Address>(address, address.label),
                child: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
