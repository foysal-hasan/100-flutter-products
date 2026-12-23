import 'package:coinwise/core/core.dart';

import '../../domain/books.dart';
import '../../domain/entry.dart';
import '../books_context.dart';
import '../pages/entry_page.dart';
import 'category_icon.dart';

class EntryTile extends StatelessWidget {
  const EntryTile(this.entry, {super.key, required this.books, this.detail});

  final Entry entry;
  final Books books;

  /// Replaces the category and account line.
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final category = books.category(entry.categoryId);
    return InkWell(
      onTap: () => context.push<void>(EntryPage(entryId: entry.id)),
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            CategoryIcon(category),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail ??
                        '${category.name} · ${books.walletName(entry.walletId)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            if (entry.receipt.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Icon(
                  Icons.receipt_outlined,
                  size: 15,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            Text(
              context.watchPreferences().signed(entry.signedAmount),
              style: context.text.titleSmall?.copyWith(
                color: entry.isIncome
                    ? context.colors.primary
                    : context.colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
