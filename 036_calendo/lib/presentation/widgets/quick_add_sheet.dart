import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/event_template.dart';
import '../../domain/quick_add.dart';
import '../calendar_context.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/event_editor_page.dart';
import '../pages/templates_page.dart';

/// Sheet for typing an event in plain words, using a template or opening the
/// full form for [day].
Future<void> showQuickAdd(BuildContext context, DateTime day) =>
    context.sheet<void>((_) => _QuickAdd(day: day));

/// 14:00 on [day], the default start of a blank event.
CalendarEvent blankEvent(DateTime day, String calendarId, int minutes) {
  final start = DateTime(day.year, day.month, day.day, 14);
  return CalendarEvent(
    id: '',
    title: '',
    calendarId: calendarId,
    start: start,
    end: start.add(Duration(minutes: minutes)),
  );
}

class _QuickAdd extends StatefulWidget {
  const _QuickAdd({required this.day});

  final DateTime day;

  @override
  State<_QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends State<_QuickAdd> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  CalendarEvent? get _draft {
    if (_text.text.trim().isEmpty) return null;
    final prefs = context.read<PrefsCubit>().state;
    final parsed = parseQuickEvent(
      _text.text,
      DateTime.now(),
      defaultMinutes: prefs.defaultMinutes,
    );
    return CalendarEvent(
      id: '',
      title: parsed.title,
      calendarId:
          context
              .read<CollectionCubit<EventCalendar>>()
              .items
              .firstOrNull
              ?.id ??
          '',
      start: parsed.start,
      end: parsed.end,
      allDay: parsed.allDay,
      location: parsed.location,
      recurrence: parsed.recurrence,
      reminders: [?prefs.defaultReminder],
    );
  }

  void _openEditor(CalendarEvent draft) =>
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => EventEditorPage(draft: draft)),
      );

  void _addNow(CalendarEvent draft) {
    context.read<CollectionCubit<CalendarEvent>>().add(
      draft.copyWith(id: newId()),
    );
    context
      ..pop<void>()
      ..toast('${draft.title} added');
  }

  @override
  Widget build(BuildContext context) {
    final draft = _draft;
    final prefs = context.prefs;
    final templates = context
        .watch<CollectionCubit<EventTemplate>>()
        .state
        .items;
    final calendars = context.watch<CollectionCubit<EventCalendar>>().items;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('New event', style: context.text.titleLarge),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('quick_text'),
          controller: _text,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Lunch with Imani friday 1pm at Fern & Fig',
          ),
        ),
        const SizedBox(height: 12),
        if (draft == null) ...[
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final template in templates)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: Icon(
                        Icons.circle,
                        size: 12,
                        color: context.calendarColor(template.calendarId),
                      ),
                      label: Text(template.title),
                      onPressed: () => _openEditor(
                        template.startingAt(
                          DateTime(
                            widget.day.year,
                            widget.day.month,
                            widget.day.day,
                            14,
                          ),
                        ),
                      ),
                    ),
                  ),
                ActionChip(
                  avatar: const Icon(Icons.tune_rounded, size: 16),
                  label: const Text('Templates'),
                  onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute<void>(
                      builder: (_) => const TemplatesPage(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _openEditor(
              blankEvent(
                widget.day,
                calendars.firstOrNull?.id ?? '',
                prefs.defaultMinutes,
              ).copyWith(reminders: [?prefs.defaultReminder]),
            ),
            icon: const Icon(Icons.edit_calendar_outlined),
            label: Text('Full form for ${Fmt.weekday(widget.day)}'),
          ),
        ] else ...[
          _Preview(draft: draft),
          const SizedBox(height: 16),
          Row(
            spacing: 10,
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _openEditor(draft),
                  child: const Text('More options'),
                ),
              ),
              Expanded(
                child: FilledButton(
                  onPressed: draft.title.isEmpty || draft.calendarId.isEmpty
                      ? null
                      : () => _addNow(draft),
                  child: const Text('Add event'),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Shows how the sentence was understood while typing.
class _Preview extends StatelessWidget {
  const _Preview({required this.draft});

  final CalendarEvent draft;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          draft.title.isEmpty ? 'Add a title' : draft.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleMedium?.copyWith(
            color: draft.title.isEmpty ? context.colors.onSurfaceVariant : null,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Pill(Fmt.weekday(draft.start), icon: Icons.event_rounded),
            Pill(context.span(draft), icon: Icons.schedule_rounded),
            if (draft.recurrence.repeats)
              Pill(
                draft.recurrence.describe(draft.start),
                icon: Icons.repeat_rounded,
              ),
            if (draft.location.isNotEmpty)
              Pill(draft.location, icon: Icons.place_outlined),
          ],
        ),
      ],
    ),
  );
}
