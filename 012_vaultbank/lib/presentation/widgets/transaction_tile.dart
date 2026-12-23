import 'package:vaultbank/core/core.dart';

import '../../domain/transaction.dart';
import '../pages/transaction_page.dart';

extension CategoryStyle on String {
  IconData get categoryIcon => switch (this) {
    'Food' => Icons.restaurant_rounded,
    'Transport' => Icons.directions_car_outlined,
    'Income' => Icons.south_west_rounded,
    'Shopping' => Icons.shopping_bag_outlined,
    'Travel' => Icons.flight_takeoff_rounded,
    'Bills' => Icons.receipt_long_outlined,
    'Leisure' => Icons.movie_outlined,
    'Health' => Icons.favorite_outline_rounded,
    'Payment' => Icons.north_east_rounded,
    _ => Icons.swap_horiz_rounded,
  };

  Color get categoryColor => switch (this) {
    'Food' => const Color(0xFFE07A2F),
    'Transport' => const Color(0xFF3D7DD8),
    'Income' => const Color(0xFF1F9D61),
    'Shopping' => const Color(0xFFC2477F),
    'Travel' => const Color(0xFF0B8A8A),
    'Bills' => const Color(0xFF6C63C7),
    'Leisure' => const Color(0xFFB8860B),
    'Health' => const Color(0xFFD1495B),
    'Payment' => const Color(0xFF4A5F8C),
    _ => const Color(0xFF6B7488),
  };
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge(this.category, {super.key, this.size = 42});

  final String category;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: category.categoryColor.withValues(alpha: 0.14),
      shape: BoxShape.circle,
    ),
    child: Icon(
      category.categoryIcon,
      size: size * 0.48,
      color: category.categoryColor,
    ),
  );
}

String signedMoney(double value) =>
    '${value > 0 ? '+' : ''}${Fmt.money(value)}';

class TransactionTile extends StatelessWidget {
  const TransactionTile(
    this.transaction, {
    super.key,
    this.detail,
    this.fromVault = false,
  });

  final BankTransaction transaction;

  /// Replaces the category and time line.
  final String? detail;

  /// Shows the amount as seen from the vault, where a deposit is positive.
  final bool fromVault;

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    final amount = fromVault ? -t.amount : t.amount;
    return InkWell(
      onTap: () => context.push<void>(TransactionPage(transactionId: t.id)),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            CategoryBadge(t.category),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    detail ??
                        '${t.category} · ${Fmt.dayMonth(t.date)}, '
                            '${Fmt.time(t.date)}',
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
            Text(
              signedMoney(amount),
              style: context.text.titleSmall?.copyWith(
                color: amount < 0 ? null : const Color(0xFF1F9D61),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
