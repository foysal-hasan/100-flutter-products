import 'package:splitly/core/core.dart';

import '../../domain/group.dart';
import '../../domain/people.dart';
import '../../domain/tab_book.dart';

Color balanceColor(BuildContext context, int cents) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return cents < 0
      ? (isDark ? const Color(0xFFFF8E8D) : const Color(0xFFCF3F3D))
      : (isDark ? const Color(0xFF46D3A6) : const Color(0xFF0B8262));
}

class Muted extends StatelessWidget {
  const Muted(this.text, {super.key, this.maxLines = 1, this.align});

  final String text;
  final int maxLines;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: maxLines,
    textAlign: align,
    overflow: TextOverflow.ellipsis,
    style: context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );
}

/// Avatar of a person id, using the account name for the user.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar(this.id, {super.key, required this.book, this.size = 42});

  final String id;
  final TabBook book;
  final double size;

  @override
  Widget build(BuildContext context) => Avatar(
    book.fullNameOf(id),
    size: size,
    color: id == me ? context.colors.primary : null,
  );
}

/// Overlapping avatars with a counter for the rest.
class AvatarStack extends StatelessWidget {
  const AvatarStack(
    this.ids, {
    super.key,
    required this.book,
    this.size = 30,
    this.max = 5,
    this.border,
  });

  final List<String> ids;
  final TabBook book;
  final double size;
  final int max;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final shown = ids.take(ids.length > max ? max - 1 : max).toList();
    final step = size * 0.78;
    final count = shown.length + (ids.length > shown.length ? 1 : 0);
    Widget ring(Widget child) => Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(1.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: border ?? context.colors.surfaceContainerLow,
      ),
      child: child,
    );
    return SizedBox(
      height: size,
      width: size + step * (count - 1),
      child: Stack(
        children: [
          for (final (i, id) in shown.indexed)
            Positioned(
              left: i * step,
              child: ring(PersonAvatar(id, book: book, size: size - 3)),
            ),
          if (ids.length > shown.length)
            Positioned(
              left: shown.length * step,
              child: ring(
                CircleAvatar(
                  backgroundColor: context.colors.onSurface,
                  child: Text(
                    '+${ids.length - shown.length}',
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.surface,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

extension CategoryStyle on ExpenseCategory {
  IconData get icon => switch (this) {
    ExpenseCategory.food => Icons.restaurant_rounded,
    ExpenseCategory.groceries => Icons.shopping_basket_outlined,
    ExpenseCategory.transport => Icons.directions_bus_outlined,
    ExpenseCategory.lodging => Icons.bed_outlined,
    ExpenseCategory.bills => Icons.receipt_long_outlined,
    ExpenseCategory.fun => Icons.celebration_outlined,
    ExpenseCategory.shopping => Icons.shopping_bag_outlined,
    ExpenseCategory.other => Icons.category_outlined,
  };

  Color get color => switch (this) {
    ExpenseCategory.food => const Color(0xFFE0703A),
    ExpenseCategory.groceries => const Color(0xFF2E9E5B),
    ExpenseCategory.transport => const Color(0xFF2F7FB8),
    ExpenseCategory.lodging => const Color(0xFF6C5CE7),
    ExpenseCategory.bills => const Color(0xFF8A6D3B),
    ExpenseCategory.fun => const Color(0xFFD6457F),
    ExpenseCategory.shopping => const Color(0xFFC08A12),
    ExpenseCategory.other => const Color(0xFF6B7280),
  };
}

extension GroupStyle on GroupKind {
  IconData get icon => switch (this) {
    GroupKind.trip => Icons.luggage_outlined,
    GroupKind.home => Icons.home_outlined,
    GroupKind.event => Icons.cake_outlined,
    GroupKind.club => Icons.sports_soccer_rounded,
    GroupKind.other => Icons.groups_outlined,
  };
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge(this.category, {super.key, this.size = 44});

  final ExpenseCategory category;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: category.color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(size * 0.36),
    ),
    child: Icon(category.icon, color: category.color, size: size * 0.48),
  );
}

/// Form row that shows a value and opens a picker.
class PickerRow extends StatelessWidget {
  const PickerRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.leading,
  });

  final String label;
  final String value;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    child: Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: Gap.md)],
        Text(
          label,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: Gap.md),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
        ),
        if (onTap != null) const Icon(Icons.expand_more_rounded, size: 20),
      ],
    ),
  );
}

/// Bottom sheet list of options. Pops the chosen value.
Future<T?> pickOption<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required T? selected,
  required String Function(T value) labelOf,
  Widget Function(T value)? leadingOf,
}) => context.sheet<T>(
  (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: context.text.titleLarge),
      const SizedBox(height: Gap.sm),
      for (final v in values)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: leadingOf?.call(v),
          title: Text(labelOf(v)),
          trailing: v == selected
              ? Icon(Icons.check_rounded, color: context.colors.primary)
              : null,
          onTap: () => context.pop(v),
        ),
    ],
  ),
);
