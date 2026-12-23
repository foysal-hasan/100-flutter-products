import 'package:flutter/services.dart';
import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';
import '../cubits/events_cubit.dart';
import '../safety/report_page.dart';
import '../safety/safety_actions.dart';
import '../safety/safety_cubit.dart';
import '../widgets/bring_list.dart';
import '../widgets/cancel_dialog.dart';
import '../widgets/cover_art.dart';
import '../widgets/event_facts.dart';
import '../widgets/event_talk.dart';
import '../widgets/event_tile.dart';
import '../widgets/lookups.dart';
import '../widgets/review_list.dart';
import '../widgets/rsvp_bar.dart';
import 'attendees_page.dart';
import 'event_form_page.dart';

class EventPage extends StatelessWidget {
  const EventPage({super.key, required this.id});

  final String id;

  String _invite(BuildContext context, Meetup e) =>
      '${e.title}\n${dayLabel(e.startsAt)} ${Fmt.date(e.startsAt)}, '
      '${timeRange(e)}\n${e.place.name}, ${e.place.address}\n'
      'Hosted by ${context.nameOf(e.hostId)}. ${priceLabel(e.priceCents)}.';

  Future<void> _menu(BuildContext context, Meetup e) async {
    final now = DateTime.now();
    final host = context.nameOf(e.hostId);
    final safety = context.read<SafetyCubit>();
    final cubit = context.read<EventsCubit>();
    final actions = <(IconData, String, VoidCallback)>[
      (
        Icons.copy_rounded,
        'Copy invitation',
        () {
          Clipboard.setData(ClipboardData(text: _invite(context, e)));
          context.toast('Invitation copied');
        },
      ),
      (
        Icons.notifications_off_outlined,
        safety.isMuted(e.id) ? 'Unmute updates' : 'Mute updates',
        () => safety.isMuted(e.id)
            ? safety.unmute(e.id)
            : showMuteSheet(context, e.id, e.title),
      ),
      if (e.isHosting) ...[
        if (!e.isPast(now) && !e.isCancelled)
          (
            Icons.edit_outlined,
            'Edit event',
            () => context.push<void>(EventFormPage(event: e)),
          ),
        (
          Icons.event_repeat_rounded,
          'Host it again',
          () => context.push<void>(EventFormPage(copyOf: e)),
        ),
        if (!e.isPast(now) && !e.isCancelled)
          (
            Icons.event_busy_outlined,
            'Cancel event',
            () async {
              final reason = await askCancelReason(context);
              if (reason != null) cubit.cancel(e.id, reason);
            },
          ),
      ] else ...[
        (
          Icons.flag_outlined,
          'Report event',
          () => context.push<void>(
            ReportPage(
              targetId: e.id,
              targetName: e.title,
              quote: e.about,
              blockId: e.hostId,
              blockName: host,
            ),
          ),
        ),
        if (!safety.isBlocked(e.hostId))
          (
            Icons.block_rounded,
            'Block $host',
            () => confirmBlock(context, e.hostId, host),
          ),
      ],
    ];
    final run = await context.sheet<VoidCallback>(
      (sheet) => Column(
        children: [
          for (final (icon, label, action) in actions)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon),
              title: Text(label),
              onTap: () => sheet.pop(action),
            ),
        ],
      ),
    );
    if (context.mounted) run?.call();
  }

  @override
  Widget build(BuildContext context) {
    final event = context.select((EventsCubit c) => c.byId(id));
    context.watch<MembersCubit>();
    if (event == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_rounded,
          title: 'This event is no longer listed',
        ),
      );
    }
    final now = DateTime.now();
    final (status, tone) = eventStatus(context, event);
    final going = event.withStatus(RsvpStatus.going);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (event.isHosting && !event.isCancelled)
            TextButton.icon(
              onPressed: () => context.push<void>(AttendeesPage(id: id)),
              icon: const Icon(Icons.how_to_reg_outlined, size: 20),
              label: const Text('Guest list'),
            ),
          IconButton(
            tooltip: 'Event options',
            onPressed: () => _menu(context, event),
            icon: const Icon(Icons.more_horiz_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      bottomNavigationBar: event.isPast(now) || event.isCancelled
          ? null
          : RsvpBar(event),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          SizedBox(height: 190, child: CoverArt.of(event, radius: 28)),
          const SizedBox(height: 18),
          Row(
            spacing: 8,
            children: [
              Flexible(child: Pill(status, color: tone)),
              Pill(event.category.label, color: event.category.color),
            ],
          ),
          const SizedBox(height: 10),
          Text(event.title, style: context.text.headlineMedium),
          if (event.cancelReason case final reason?) ...[
            const SizedBox(height: 12),
            AppCard(
              color: context.colors.error.withValues(alpha: 0.08),
              child: Text(reason, style: context.text.bodyLarge),
            ),
          ],
          const SizedBox(height: 16),
          EventFacts(event),
          const SizedBox(height: 16),
          Text(event.about, style: context.text.bodyLarge),
          SectionHeader(
            event.isPast(now) ? 'Who was there' : 'Who is coming',
            actionLabel: 'See all',
            onAction: () => context.push<void>(AttendeesPage(id: id)),
          ),
          SeatSummary(event: event, going: going),
          if (event.items.isNotEmpty) BringList(event),
          if (event.reviews.isNotEmpty || event.canReview('me', now))
            ReviewList(event),
          EventTalk(event),
        ],
      ),
    );
  }
}
