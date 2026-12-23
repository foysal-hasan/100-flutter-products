import 'package:parcelo/core/core.dart';

import '../../domain/address.dart';
import 'address_form_page.dart';

/// Address book. In picking mode a tap returns the address.
class AddressesPage extends StatefulWidget {
  const AddressesPage({super.key, this.isPicking = false});

  final bool isPicking;

  @override
  State<AddressesPage> createState() => _AddressesPageState();
}

class _AddressesPageState extends State<AddressesPage> {
  String _query = '';

  void _add() => context.push<void>(const AddressFormPage());

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.isPicking ? 'Send to' : 'Address book'),
      actions: [
        IconButton(
          tooltip: 'Add address',
          onPressed: _add,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: CollectionView<Address>(
      empty: EmptyState(
        icon: Icons.contacts_outlined,
        title: 'No addresses yet',
        message: 'Save people and shops you send to.',
        actionLabel: 'Add address',
        onAction: _add,
      ),
      builder: (context, all) {
        final query = _query.trim().toLowerCase();
        final shown =
            all
                .where(
                  (a) =>
                      !(widget.isPicking && a.isHome) &&
                      '${a.name} ${a.street} ${a.town}'.toLowerCase().contains(
                        query,
                      ),
                )
                .toList()
              ..sort((a, b) {
                if (a.isHome != b.isHome) return a.isHome ? -1 : 1;
                return a.name.compareTo(b.name);
              });
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            SearchField(
              hint: 'Name, street or town',
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 14),
            if (shown.isEmpty)
              EmptyState(
                icon: Icons.search_off_rounded,
                title: 'No address found',
                actionLabel: 'Add address',
                onAction: _add,
              )
            else
              Card(
                child: Column(
                  children: [
                    for (final (i, address) in shown.indexed) ...[
                      if (i > 0) const Divider(indent: 70),
                      ListTile(
                        leading: address.isHome
                            ? CircleAvatar(
                                backgroundColor: context.colors.primary,
                                foregroundColor: context.colors.onPrimary,
                                child: const Icon(Icons.home_rounded),
                              )
                            : Avatar(address.name, size: 40),
                        title: Text(address.name),
                        subtitle: Text(
                          '${address.street}\n'
                          '${address.postcode} ${address.town}',
                        ),
                        onTap: () => widget.isPicking
                            ? context.pop(address)
                            : context.push<void>(
                                AddressFormPage(address: address),
                              ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}
