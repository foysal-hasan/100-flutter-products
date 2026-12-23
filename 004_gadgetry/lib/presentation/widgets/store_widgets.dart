import 'package:gadgetry/core/core.dart';

import '../../domain/claim.dart';
import '../../domain/gadget.dart';
import '../../domain/matching.dart' show compareLimit;
import '../../domain/notice.dart';
import '../../domain/order.dart';
import '../../domain/trade_in.dart';
import '../cubits/preferences_cubit.dart';
import '../pages/inbox_page.dart';
import '../service_desk.dart';

/// Green used for savings and winners, readable in both themes.
Color goodColor(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
    ? const Color(0xFF4FD1A5)
    : const Color(0xFF0B7A58);

/// The current inbox; rebuilds with everything it derives from.
List<Notice> watchInbox(BuildContext context) => buildInbox(
  now: DateTime.now(),
  gadgets: context.watch<CollectionCubit<Gadget>>().items,
  alerts: context.watch<CollectionCubit<PriceAlert>>().items,
  orders: context.watch<CollectionCubit<Order>>().items,
  claims: context.watch<CollectionCubit<Claim>>().items,
  devices: watchDevices(context),
  tradeIns: context.watch<CollectionCubit<TradeIn>>().items,
  muted: context.watch<PreferencesCubit>().state.muted,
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
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

/// Puts a gadget on the comparison table. Another category starts a new one.
class CompareButton extends StatelessWidget {
  const CompareButton({super.key, required this.gadget});

  final Gadget gadget;

  void _toggle(BuildContext context) {
    final preferences = context.read<PreferencesCubit>();
    final gadgets = context.read<CollectionCubit<Gadget>>();
    final compared = preferences.state.compared;
    final isOther =
        !compared.contains(gadget.id) &&
        compared.any((id) => gadgets.byId(id)?.category != gadget.category);
    preferences.toggleCompared(gadget.id, startOver: isOther);
    if (isOther) {
      context.toast('New comparison: ${gadget.category.toLowerCase()}');
    } else if (!compared.contains(gadget.id) &&
        compared.length == compareLimit) {
      context.toast('Up to $compareLimit at once, the oldest made room');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompared = context
        .watch<PreferencesCubit>()
        .state
        .compared
        .contains(gadget.id);
    return IconButton(
      tooltip: isCompared ? 'Remove from comparison' : 'Compare',
      visualDensity: VisualDensity.compact,
      onPressed: () => _toggle(context),
      icon: Icon(
        isCompared ? Icons.check_box_rounded : Icons.add_box_outlined,
        color: isCompared ? context.colors.primary : null,
      ),
    );
  }
}

/// Current price, with the highest earlier price struck through.
class PriceLabel extends StatelessWidget {
  const PriceLabel(this.gadget, {super.key, this.style});

  final Gadget gadget;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text.rich(
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    TextSpan(
      text: Fmt.money(gadget.price, decimals: 0),
      style: style ?? context.text.titleMedium,
      children: [
        if (gadget.highestPrice > gadget.price) ...[
          const TextSpan(text: '  '),
          TextSpan(
            text: Fmt.money(gadget.highestPrice, decimals: 0),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    ),
  );
}

/// Label on the left, value on the right.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key, this.style, this.color});

  final String label;
  final String value;
  final TextStyle? style;
  final Color? color;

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
            style: (style ?? context.text.titleSmall)?.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}

/// Selectable card with a title and a detail line.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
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
  final String? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: isSelected
          ? context.colors.primary.withValues(alpha: 0.08)
          : context.colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          width: isSelected ? 1.6 : 1,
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

/// Vertical progress shared by orders and repairs.
class StageList extends StatelessWidget {
  const StageList({super.key, required this.steps});

  final List<({String label, DateTime at, bool isDone})> steps;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, step) in steps.indexed)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            SizedBox(
              height: i == steps.length - 1 ? 24 : 40,
              child: Column(
                children: [
                  const SizedBox(height: 4),
                  Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: step.isDone ? context.colors.primary : null,
                      border: Border.all(
                        width: 1.5,
                        color: step.isDone
                            ? context.colors.primary
                            : context.colors.outline,
                      ),
                    ),
                  ),
                  if (i < steps.length - 1)
                    Expanded(
                      child: Container(
                        width: 1.5,
                        color: context.colors.outlineVariant,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Text(
                step.label,
                style: step.isDone
                    ? context.text.titleSmall
                    : context.text.bodyMedium,
              ),
            ),
            Text(
              '${Fmt.dayMonth(step.at)}, ${Fmt.time(step.at)}',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
    ],
  );
}
