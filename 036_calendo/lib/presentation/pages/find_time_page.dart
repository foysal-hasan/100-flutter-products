import 'package:calendo/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/availability.dart';
import '../../domain/contact.dart';
import '../../domain/event.dart';
import '../calendar_context.dart';
import '../cubits/prefs_cubit.dart';
import 'event_editor_page.dart';

/// Suggests times when the user and chosen guests are all free. Pops with the
/// chosen start when [picking]; otherwise opens a new event.
class FindTimePage extends StatefulWidget {
  const FindTimePage({
    super.key,
    this.guestIds = const {},
    this.minutes = 30,
    this.picking = false,
  });

  final Set<String> guestIds;
  final int minutes;
  final bool picking;

  @override
  State<FindTimePage> createState() => _FindTimePageState();
}

class _FindTimePageState extends State<FindTimePage> {
  late final _guests = {...widget.guestIds};
  late int _minutes = widget.minutes;
  int _days = 7;

  void _choose(TimeSlot slot) {
    if (widget.picking) return context.pop(slot.start);
    final calendars = context.read<CollectionCubit<EventCalendar>>().items;
    context.push<void>(
      EventEditorPage(
        draft: CalendarEvent(
          id: '',
          title: '',
          calendarId: calendars.firstOrNull?.id ?? '',
          start: slot.start,
          end: slot.end,
          guests: {for (final id in _guests) id: Rsvp.pending},
          reminders: [?context.read<PrefsCubit>().state.defaultReminder],
        ),
      ),
    );
  }

  Future<void> _copy(Map<DateTime, List<TimeSlot>> days) async {
    final use24h = context.read<PrefsCubit>().state.use24h;
    final lines = [
      'I am free for ${minutesLabel(_minutes)} at these times:',
      for (final MapEntry(key: day, value: slots) in days.entries)
        '${Fmt.weekday(day)}: '
            '${slots.map((s) => formatClock(s.start, use24h: use24h)).join(', ')}',
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (mounted) context.toast('Availability copied, ready to paste');
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final prefs = context.prefs;
    final contacts = context.watch<CollectionCubit<Contact>>().state.items;
    final slots = suggestTimes(
      occurrences: context.occurrences(now.dateOnly, addDays(now, _days + 1)),
      guests: contacts.where((c) => _guests.contains(c.id)).toList(),
      firstDay: now,
      days: _days,
      duration: Duration(minutes: _minutes),
      prefs: prefs,
      now: now,
    );
    final byDay = <DateTime, List<TimeSlot>>{};
    for (final slot in slots) {
      byDay.putIfAbsent(slot.start.dateOnly, () => []).add(slot);
    }
    final lengths = {15, 30, 45, 60, 90, 120, _minutes}.toList()..sort();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Find a time'),
        actions: [
          IconButton(
            tooltip: 'Copy availability',
            onPressed: byDay.isEmpty ? null : () => _copy(byDay),
            icon: const Icon(Icons.content_copy_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text('With', style: context.text.titleSmall),
          const SizedBox(height: 8),
          SizedBox(
            height: 82,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final c in contacts)
                  _GuestToggle(
                    contact: c,
                    selected: _guests.contains(c.id),
                    onTap: () => setState(
                      () => _guests.contains(c.id)
                          ? _guests.remove(c.id)
                          : _guests.add(c.id),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text('For', style: context.text.titleSmall),
          const SizedBox(height: 8),
          ChoiceChips<int>(
            values: lengths,
            selected: _minutes,
            labelOf: minutesLabel,
            onSelected: (m) => setState(() => _minutes = m),
          ),
          const SizedBox(height: 14),
          Text('Within', style: context.text.titleSmall),
          const SizedBox(height: 8),
          ChoiceChips<int>(
            values: const [3, 7, 14],
            selected: _days,
            labelOf: (d) => '$d days',
            onSelected: (d) => setState(() => _days = d),
          ),
          if (byDay.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: EmptyState(
                icon: Icons.event_busy_rounded,
                title: 'No shared gap',
                message:
                    'Nobody has ${minutesLabel(_minutes)} free together '
                    'between ${prefs.workStart}:00 and ${prefs.workEnd}:00.',
                actionLabel: _days < 14 ? 'Look two weeks ahead' : null,
                onAction: () => setState(() => _days = 14),
              ),
            ),
          for (final MapEntry(key: day, value: slots) in byDay.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 22, bottom: 10),
              child: Text(
                '${relativeDay(day)}, ${Fmt.dayMonth(day)}',
                style: context.text.titleMedium,
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final slot in slots)
                  ActionChip(
                    backgroundColor: context.colors.primary.withValues(
                      alpha: 0.08,
                    ),
                    side: BorderSide(
                      color: context.colors.primary.withValues(alpha: 0.3),
                    ),
                    label: Text(
                      '${context.clock(slot.start)} – ${context.clock(slot.end)}',
                    ),
                    onPressed: () => _choose(slot),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _GuestToggle extends StatelessWidget {
  const _GuestToggle({
    required this.contact,
    required this.selected,
    required this.onTap,
  });

  final Contact contact;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 68,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2,
                  color: selected ? context.colors.primary : Colors.transparent,
                ),
              ),
              child: Avatar(contact.name),
            ),
            const SizedBox(height: 4),
            Text(
              contact.name.split(' ').first,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium?.copyWith(
                color: selected ? context.colors.primary : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
