import 'package:nestling/core/core.dart';

import '../../domain/assembly.dart';
import '../../domain/furniture.dart';
import '../../domain/notice.dart';
import '../../domain/order.dart';
import '../../domain/samples.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/furniture_page.dart';
import '../pages/inbox_page.dart';
import 'room_scene.dart';

/// The current inbox; rebuilds with everything it derives from.
List<Notice> watchInbox(BuildContext context) => buildInbox(
  now: DateTime.now(),
  orders: context.watch<CollectionCubit<Order>>().items,
  samples: context.watch<CollectionCubit<SampleBox>>().items,
  parts: context.watch<CollectionCubit<PartRequest>>().items,
);

/// Older messages count as seen.
bool isUnread(Notice notice, Set<String> read, DateTime now) =>
    !read.contains(notice.id) && now.difference(notice.at).inDays < 14;

class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final read = context.watch<PreferencesCubit>().state.read;
    final unread = watchInbox(context).where((n) => isUnread(n, read, now));
    return IconButton(
      tooltip: 'Inbox',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: unread.length,
        isLabelVisible: unread.isNotEmpty,
        child: const Icon(Icons.mail_outline_rounded),
      ),
    );
  }
}

class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.furnitureId});

  final String furnitureId;

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<CollectionCubit<SavedItem>>();
    final isSaved = saved.byId(furnitureId) != null;
    return IconButton(
      tooltip: isSaved ? 'Remove from saved' : 'Save',
      onPressed: () => isSaved
          ? saved.remove(furnitureId)
          : saved.add(SavedItem(furnitureId)),
      icon: Icon(
        isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isSaved ? context.colors.primary : null,
      ),
    );
  }
}

/// Lead time in words.
String leadLabel(int days) => switch (days) {
  0 => 'In stock',
  < 7 => 'Ready in $days days',
  _ =>
    'Made for you in ${(days / 7).round()} '
        '${(days / 7).round() == 1 ? 'week' : 'weeks'}',
};

/// Scene, name, price and size of one piece.
class PieceCard extends StatelessWidget {
  const PieceCard(this.piece, {super.key});

  final Furniture piece;

  @override
  Widget build(BuildContext context) {
    final units = context.watch<PreferencesCubit>().state;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => context.push<void>(FurniturePage(furnitureId: piece.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: RoomScene([piece])),
          const SizedBox(height: Gap.sm),
          Text(
            piece.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleSmall,
          ),
          Text(
            '${units.length(piece.widthCm)} wide, '
            '${piece.leadDays == 0 ? 'in stock' : '${piece.leadDays} days'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Text(
            Fmt.money(piece.price, decimals: 0),
            style: context.text.titleMedium,
          ),
        ],
      ),
    );
  }
}

/// Selectable card with a title, a detail line and a price.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.title,
    required this.detail,
    required this.isSelected,
    required this.onTap,
    this.trailing,
    this.leading,
  });

  final String title;
  final String detail;
  final bool isSelected;
  final VoidCallback? onTap;
  final String? trailing;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: isSelected
          ? context.colors.primary.withValues(alpha: 0.10)
          : context.colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          width: isSelected ? 1.8 : 1,
          color: isSelected
              ? context.colors.primary
              : context.colors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            spacing: Gap.md,
            children: [
              ?leading,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.text.titleSmall),
                    Text(
                      detail,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null)
                Text(trailing!, style: context.text.titleSmall),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Label on the left, value on the right.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.style});

  final String label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.lg,
      children: [
        Expanded(
          child: Text(
            label,
            style:
                style ??
                context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: style ?? context.text.titleSmall,
          ),
        ),
      ],
    ),
  );
}

/// Itemised total shared by the cart, checkout and orders.
class Bill extends StatelessWidget {
  const Bill({
    super.key,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.service,
    required this.total,
    this.carrying = 0,
  });

  final double subtotal;
  final double discount;
  final double shipping;
  final double service;
  final double carrying;
  final double total;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      InfoRow('Furniture', Fmt.money(subtotal)),
      if (discount > 0) InfoRow('Discount', '-${Fmt.money(discount)}'),
      InfoRow('Delivery', shipping == 0 ? 'Free' : Fmt.money(shipping)),
      if (service > 0) InfoRow('Service', Fmt.money(service)),
      if (carrying > 0)
        InfoRow('Two more hands for the stairs', Fmt.money(carrying)),
      const Divider(height: Gap.xl),
      InfoRow('Total', Fmt.money(total), style: context.text.titleLarge),
    ],
  );
}
