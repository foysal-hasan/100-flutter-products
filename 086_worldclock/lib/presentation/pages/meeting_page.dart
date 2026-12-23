import 'package:flutter/services.dart';
import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/alarm.dart';
import '../../domain/meeting.dart';
import '../../domain/person.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/attendee_strips.dart';
import '../widgets/common.dart';
import '../widgets/person_tile.dart';
import '../widgets/ticking.dart';
import 'meeting_form_page.dart';

class MeetingPage extends StatelessWidget {
  const MeetingPage({super.key, required this.meetingId});

  final String meetingId;

  @override
  Widget build(BuildContext context) {
    final meeting = context.select(
      (CollectionCubit<Meeting> c) =>
          c.state.items.where((m) => m.id == meetingId).firstOrNull,
    );
    if (meeting == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.event_busy_outlined,
          title: 'This meeting was deleted',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit meeting',
            onPressed: () =>
                context.push<void>(MeetingFormPage(meeting: meeting)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete meeting',
            onPressed: () => context
              ..removeWithUndo<Meeting>(meeting, '${meeting.title} deleted')
              ..pop<void>(),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: Ticking(
        builder: (context, utc) => _MeetingBody(meeting: meeting, utc: utc),
      ),
    );
  }
}

class _MeetingBody extends StatelessWidget {
  const _MeetingBody({required this.meeting, required this.utc});

  final Meeting meeting;
  final DateTime utc;

  List<Attendee> _attendees(BuildContext context, Prefs prefs) {
    final people = context.watch<CollectionCubit<Person>>().items;
    return [
      (person: prefs.self, city: prefs.home),
      for (final person in people)
        if (meeting.personIds.contains(person.id))
          (person: person, city: catalogCity(person.cityId)),
    ];
  }

  Future<void> _copy(
    BuildContext context,
    List<Attendee> attendees,
    DateTime start,
  ) async {
    final clock = context.read<PrefsCubit>().state.clock;
    final cities = {for (final a in attendees) a.city.id: a.city}.values;
    await Clipboard.setData(
      ClipboardData(
        text: [
          '${meeting.title}, ${meeting.durationMinutes} min',
          for (final city in cities)
            '${city.name}: ${Fmt.weekday(city.timeAt(start))} '
                '${clock(city.timeAt(start))}',
          if (meeting.notes.isNotEmpty) meeting.notes,
        ].join('\n'),
      ),
    );
    if (context.mounted) context.toast('Invite copied with every local time');
  }

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final home = prefs.home;
    final anchor = catalogCity(meeting.anchorCityId);
    final attendees = _attendees(context, prefs);
    final next = meeting.nextStart(anchor, utc);
    final start = next ?? meeting.startUtc;
    final local = home.timeAt(start);
    final shift = firstShift(meeting, anchor, home, utc);
    final muted = context.colors.onSurfaceVariant;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Text(meeting.title, style: context.text.headlineMedium),
        const SizedBox(height: 6),
        Text(
          next == null
              ? 'Finished'
              : next.isAfter(utc)
              ? 'Starts ${untilLabel(utc, next)}'
              : 'In progress',
          style: context.text.titleMedium?.copyWith(
            color: next == null ? muted : context.colors.tertiary,
          ),
        ),
        const SizedBox(height: 18),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              FactRow('Date', Fmt.pattern('EEEE, d MMMM', local)),
              FactRow(
                'Your time',
                '${prefs.clock(local)} to '
                    '${prefs.clock(local.add(meeting.duration))}',
              ),
              FactRow('Follows the clock in', anchor.name),
              FactRow('Repeats', meeting.repeat.label),
            ],
          ),
        ),
        if (shift != null) ...[
          const SizedBox(height: 12),
          _ShiftNotice(
            text:
                'From ${Fmt.date(home.timeAt(shift))} this starts at '
                '${prefs.clock(home.timeAt(shift))} for you, because clocks '
                'change.',
          ),
        ],
        const SectionHeader('Everyone\'s day'),
        AttendeeStrips(
          people: attendees,
          home: home,
          start: start,
          duration: meeting.duration,
          clock: prefs.clock,
        ),
        if (meeting.notes.isNotEmpty) ...[
          const SectionHeader(
            'Notes',
            padding: EdgeInsets.only(top: 12, bottom: 8),
          ),
          Text(meeting.notes, style: context.text.bodyLarge),
        ],
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => _copy(context, attendees, start),
          icon: const Icon(Icons.copy_rounded),
          label: const Text('Copy invite text'),
        ),
        const SectionHeader('Attendees now'),
        PeopleCard(people: [for (final a in attendees) a.person], utc: utc),
        if (meeting.repeat != MeetingRepeat.none) ...[
          const SectionHeader('Next dates'),
          Card(
            child: Column(
              children: [
                for (final date in meeting.upcoming(anchor, utc, count: 5))
                  ListTile(
                    dense: true,
                    title: Text(
                      Fmt.weekday(home.timeAt(date)),
                      style: context.text.titleSmall,
                    ),
                    trailing: Text(
                      prefs.clock(home.timeAt(date)),
                      style: context.text.titleSmall,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ShiftNotice extends StatelessWidget {
  const _ShiftNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: context.colors.tertiary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.update_rounded, color: context.colors.tertiary, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: context.text.bodyMedium)),
      ],
    ),
  );
}
