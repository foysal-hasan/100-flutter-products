import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/alarm.dart';
import '../../domain/meeting.dart';
import '../../domain/person.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/attendee_strips.dart';
import '../widgets/common.dart';
import '../widgets/meeting_card.dart';
import '../widgets/ticking.dart';
import 'city_page.dart';
import 'meeting_form_page.dart';
import 'person_form_page.dart';

class PersonPage extends StatelessWidget {
  const PersonPage({super.key, required this.personId});

  final String personId;

  @override
  Widget build(BuildContext context) {
    final person = context.select(
      (CollectionCubit<Person> c) =>
          c.state.items.where((p) => p.id == personId).firstOrNull,
    );
    if (person == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'This person was removed',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit person',
            onPressed: () => context.push<void>(PersonFormPage(person: person)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Remove person',
            onPressed: () => context
              ..removeWithUndo<Person>(person, '${person.name} removed')
              ..pop<void>(),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: Ticking(
        builder: (context, utc) => _PersonBody(person: person, utc: utc),
      ),
    );
  }
}

class _PersonBody extends StatelessWidget {
  const _PersonBody({required this.person, required this.utc});

  final Person person;
  final DateTime utc;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final city = catalogCity(person.cityId);
    final local = city.timeAt(utc);
    final availability = person.availabilityAt(city, utc);
    final shift = person.nextShift(city, utc);
    final meetings = [
      for (final meeting in context.watch<CollectionCubit<Meeting>>().items)
        if (meeting.personIds.contains(person.id)) meeting,
    ];
    final upcoming = [
      for (final meeting in meetings)
        if (meeting.nextStart(catalogCity(meeting.anchorCityId), utc) != null)
          meeting,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        Row(
          children: [
            Avatar(person.name, size: 68),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.name, style: context.text.headlineSmall),
                  Text(
                    person.role,
                    style: context.text.bodyLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        AppCard(
          onTap: () => context.push<void>(CityPage(cityId: city.id)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      prefs.clock(local),
                      style: context.text.displaySmall,
                    ),
                  ),
                  Pill(
                    availability.label,
                    color: availabilityColor(availability),
                  ),
                ],
              ),
              Text(
                '${Fmt.weekday(local)} in ${city.name}',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              DayStrip(
                attendee: (person: person, city: city),
                home: prefs.home,
                day: prefs.home.timeAt(utc),
                marker: utc,
              ),
              const SizedBox(height: 8),
              Text(
                'Their day on your clock, ${prefs.home.name}',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              FactRow(
                'Works',
                '${weekdaysLabel(person.workdays)}, '
                    '${prefs.minuteOfDay(person.workStart)} to '
                    '${prefs.minuteOfDay(person.workEnd)}',
              ),
              if (availability != Availability.working && shift != null)
                FactRow('Back at work', untilLabel(utc, shift)),
              if (person.notes.isNotEmpty) FactRow('Notes', person.notes),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () =>
              context.push<void>(MeetingFormPage(invitees: [person.id])),
          icon: const Icon(Icons.event_available_rounded),
          label: Text('Plan a meeting with ${person.name.split(' ').first}'),
        ),
        if (upcoming.isNotEmpty) ...[
          const SectionHeader('Upcoming together'),
          for (final meeting in upcoming)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MeetingCard(meeting: meeting, utc: utc),
            ),
        ],
      ],
    );
  }
}
