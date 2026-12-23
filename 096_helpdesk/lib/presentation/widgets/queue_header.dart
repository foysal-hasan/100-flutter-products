import 'package:helpdesk/core/core.dart';

import '../../domain/ticket_view.dart';

/// Scrolling queue views, each with its live ticket count.
class ViewStrip extends StatelessWidget {
  const ViewStrip({
    super.key,
    required this.views,
    required this.selected,
    required this.countOf,
    required this.onSelected,
  });

  final List<TicketView> views;
  final TicketView selected;
  final int Function(TicketView view) countOf;
  final ValueChanged<TicketView> onSelected;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      spacing: Gap.sm,
      children: [
        for (final v in views)
          _ViewTile(
            view: v,
            count: countOf(v),
            active: v.id == selected.id,
            onTap: () => onSelected(v),
          ),
      ],
    ),
  );
}

class _ViewTile extends StatelessWidget {
  const _ViewTile({
    required this.view,
    required this.count,
    required this.active,
    required this.onTap,
  });

  final TicketView view;
  final int count;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final alarming = view.id == 'risk' && count > 0;
    final foreground = active
        ? context.colors.onPrimary
        : context.colors.onSurface;
    return Material(
      color: active
          ? context.colors.primary
          : context.colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: active
              ? context.colors.primary
              : context.colors.outlineVariant,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$count',
                style: context.text.titleLarge?.copyWith(
                  color: active
                      ? foreground
                      : alarming
                      ? context.colors.error
                      : foreground,
                ),
              ),
              Text(
                view.name,
                style: context.text.labelMedium?.copyWith(color: foreground),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QueueCaption extends StatelessWidget {
  const QueueCaption({
    super.key,
    required this.count,
    required this.sort,
    required this.canSelect,
  });

  final int count;
  final TicketSort sort;
  final bool canSelect;

  @override
  Widget build(BuildContext context) {
    final style = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Row(
        children: [
          Expanded(child: Text('$count shown · ${sort.label}', style: style)),
          if (canSelect) Text('Hold to select', style: style),
        ],
      ),
    );
  }
}
