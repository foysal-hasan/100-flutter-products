import 'package:pantrypal/core/core.dart';

import '../../domain/catalog.dart';
import '../../domain/pantry_item.dart';
import '../formatting.dart';
import '../widgets/item_sheets.dart';
import '../widgets/product_art.dart';
import 'item_form_page.dart';

/// Finds a product at home or in the catalogue before creating a new one.
class AddPage extends StatefulWidget {
  const AddPage({super.key});

  @override
  State<AddPage> createState() => _AddPageState();
}

class _AddPageState extends State<AddPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add food')),
    body: CollectionView<PantryItem>(
      builder: (context, items) {
        final q = _query.trim().toLowerCase();
        final mine =
            items.where((i) => i.name.toLowerCase().contains(q)).toList()
              ..sort((a, b) => a.name.compareTo(b.name));
        final names = {for (final i in items) i.name.toLowerCase()};
        final products = catalog
            .where(
              (p) =>
                  !names.contains(p.name.toLowerCase()) &&
                  p.name.toLowerCase().contains(q),
            )
            .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          children: [
            SearchField(
              hint: 'What did you bring home?',
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: Gap.md),
            AppCard(
              onTap: () =>
                  context.push<void>(ItemFormPage(name: _query.trim())),
              child: Row(
                spacing: Gap.md,
                children: [
                  Icon(Icons.edit_note_rounded, color: context.colors.primary),
                  Expanded(
                    child: Text(
                      q.isEmpty
                          ? 'Create something new'
                          : 'Create "${_query.trim()}"',
                      style: context.text.titleSmall,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            if (products.isNotEmpty) ...[
              const SectionHeader('New to your pantry'),
              for (final p in products)
                _ProductRow(
                  art: p.art,
                  title: p.name,
                  detail: '${p.group.label}, ${p.kind.label.toLowerCase()}',
                  onTap: () => context.push<void>(ItemFormPage(product: p)),
                ),
            ],
            if (mine.isNotEmpty) ...[
              const SectionHeader('Top up'),
              for (final i in mine)
                _ProductRow(
                  art: i.art,
                  title: i.name,
                  detail: '${amountLabel(i.quantity, i.unit)} at home',
                  onTap: () =>
                      context.sheet<void>((_) => AddStockSheet(item: i)),
                ),
            ],
          ],
        );
      },
    ),
  );
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    required this.art,
    required this.title,
    required this.detail,
    required this.onTap,
  });

  final String art;
  final String title;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 3),
    leading: ProductTile(art, size: 48),
    title: Text(title, style: context.text.titleSmall),
    subtitle: Text(detail),
    trailing: Icon(
      Icons.add_circle_outline_rounded,
      color: context.colors.primary,
    ),
    onTap: onTap,
  );
}
