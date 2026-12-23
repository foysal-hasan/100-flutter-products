import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/timeline.dart';
import '../calendar_context.dart';
import '../cubits/selected_day_cubit.dart';
import '../pages/event_detail_page.dart';
import 'quick_add_sheet.dart';

class EventRow extends StatelessWidget {
  const EventRow({
    super.key,
    required this.event,
    this.siblings = const [],
    this.showDate = false,
  });

  final CalendarEvent event;

  /// Other occurrences checked for overlaps.
  final List<CalendarEvent> siblings;
  final bool showDate;

  @override
  Widget build(BuildContext context) {
    final color = context.calendarColor(event.calendarId);
    final declined = event.response == Rsvp.declined;
    final pending = event.response == Rsvp.pending;
    final isPast = event.end.isBefore(DateTime.now());
    final conflicts = conflictsFor(event, siblings).isNotEmpty;
    final subtitle = [
      if (showDate) Fmt.weekday(event.start),
      context.span(event),
      if (event.location.isNotEmpty) event.location,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Opacity(
        opacity: isPast || declined ? 0.6 : 1,
        child: Material(
          color: pending
              ? context.colors.surfaceContainerLow
              : Color.alphaBlend(
                  color.withValues(alpha: 0.10),
                  context.colors.surfaceContainerLow,
                ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: pending
                ? BorderSide(color: color.withValues(alpha: 0.6))
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push<void>(
              EventDetailPage(eventId: event.id, start: event.start),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text(
                          event.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium?.copyWith(
                            fontSize: 15,
                            decoration: declined
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (pending) ...[
                    const SizedBox(width: 8),
                    Pill('Invited', color: color),
                  ],
                  if (event.recurrence.repeats) ...[
                    const SizedBox(width: 8),
                    Icon(
                      Icons.repeat_rounded,
                      size: 16,
                      semanticLabel: 'Repeats',
                      color: context.colors.onSurfaceVariant,
                    ),
                  ],
                  if (conflicts) ...[
                    const SizedBox(width: 8),
                    Tooltip(
                      message: 'Overlaps another event',
                      child: Icon(
                        Icons.warning_amber_rounded,
                        size: 18,
                        color: context.colors.tertiary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AddEventButton extends StatelessWidget {
  const AddEventButton({super.key, required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) => FloatingActionButton(
    heroTag: tag,
    tooltip: 'New event',
    onPressed: () =>
        showQuickAdd(context, context.read<SelectedDayCubit>().state),
    child: const Icon(Icons.add_rounded),
  );
}

/// Icon and text line of a detail page, optionally tappable.
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22, color: context.colors.onSurfaceVariant),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.text.bodyLarge),
                if (subtitle != null)
                  Text(
                    subtitle!,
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
  );
}
