import 'package:velour/core/core.dart';

import '../../domain/appointment.dart';
import '../../domain/garment.dart';
import '../../domain/notice.dart';
import '../../domain/order.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/garment_page.dart';
import '../pages/inbox_page.dart';
import 'product_thumb.dart';

/// The current inbox; rebuilds with everything it derives from.
List<Notice> watchInbox(BuildContext context) => buildInbox(
  now: DateTime.now(),
  orders: context.watch<CollectionCubit<Order>>().items,
  appointments: context.watch<CollectionCubit<Appointment>>().items,
  stylists: context.watch<CollectionCubit<Stylist>>().items,
);

/// Older messages count as seen.
bool isUnread(Notice notice, Set<String> read, DateTime now) =>
    !read.contains(notice.id) && now.difference(notice.at).inDays < 14;

/// Solid selected segment, square like the rest of the house.
ButtonStyle segmentStyle(BuildContext context) => SegmentedButton.styleFrom(
  backgroundColor: context.colors.surfaceContainerLow,
  selectedBackgroundColor: context.colors.primary,
  selectedForegroundColor: context.colors.onPrimary,
  side: BorderSide(color: context.colors.outlineVariant),
  shape: const RoundedRectangleBorder(),
);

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
  const SaveButton({super.key, required this.garmentId, this.color});

  final String garmentId;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final saved = context.watch<CollectionCubit<SavedItem>>();
    final isSaved = saved.byId(garmentId) != null;
    return IconButton(
      tooltip: isSaved ? 'Remove from saved' : 'Save',
      onPressed: () =>
          isSaved ? saved.remove(garmentId) : saved.add(SavedItem(garmentId)),
      icon: Icon(
        isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
        color: color,
      ),
    );
  }
}

/// Portrait tile of a garment with name and price.
class PieceTile extends StatelessWidget {
  const PieceTile(this.piece, {super.key});

  final Garment piece;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(GarmentPage(garmentId: piece.id)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ProductThumb(garmentId: piece.id, width: null, height: null),
              Positioned(
                top: 0,
                right: 0,
                child: SaveButton(
                  garmentId: piece.id,
                  color: const Color(0xFF3A332A),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          piece.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall,
        ),
        Text(
          piece.isSoldOut
              ? 'Sold out'
              : '${Fmt.money(piece.price, decimals: 0)}, '
                    '${piece.colours.length} colours',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

/// Serif section title with a hairline above.
class ChapterTitle extends StatelessWidget {
  const ChapterTitle(this.title, {super.key, this.actionLabel, this.onAction});

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            title,
            style: context.text.titleLarge?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(decoration: TextDecoration.underline),
            ),
          ),
      ],
    ),
  );
}

/// Bordered choice with a title and a detail line.
class OptionRow extends StatelessWidget {
  const OptionRow({
    super.key,
    required this.title,
    required this.detail,
    required this.isSelected,
    required this.onTap,
    this.trailing,
  });

  final String title;
  final String detail;
  final bool isSelected;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLow,
          border: Border.all(
            width: isSelected ? 1.6 : 1,
            color: isSelected
                ? context.colors.onSurface
                : context.colors.outlineVariant,
          ),
        ),
        child: Row(
          spacing: Gap.md,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    detail,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    ),
  );
}
