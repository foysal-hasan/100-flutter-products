import 'package:stockroom/core/core.dart';

import '../../domain/product.dart';
import '../../domain/purchase_order.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import 'supplier_form_page.dart';
import 'supplier_page.dart';

class SuppliersPage extends StatelessWidget {
  const SuppliersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final products = context.watch<CollectionCubit<Product>>().items;
    return Scaffold(
      appBar: AppBar(title: const Text('Suppliers')),
      floatingActionButton: context.role.canManage
          ? FloatingActionButton.extended(
              heroTag: 'new_supplier',
              onPressed: () => context.push<void>(const SupplierFormPage()),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Supplier'),
            )
          : null,
      body: CollectionView<Supplier>(
        empty: const EmptyState(
          icon: Icons.local_shipping_outlined,
          title: 'No suppliers yet',
        ),
        builder: (context, suppliers) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
          children: [
            RowGroup(
              children: [
                for (final s in suppliers)
                  InfoTile(
                    leading: Avatar(s.name, size: 40),
                    title: s.name,
                    subtitle:
                        '${products.where((p) => p.supplierId == s.id).length} items · ${s.leadDays} days lead time',
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () =>
                        context.push<void>(SupplierPage(supplierId: s.id)),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
