import 'package:calendo/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/event.dart';
import '../../domain/ics.dart';
import '../calendar_context.dart';

/// Pastes iCalendar text and previews the events before adding them.
class ImportPage extends StatefulWidget {
  const ImportPage({super.key, required this.calendarId});

  final String calendarId;

  @override
  State<ImportPage> createState() => _ImportPageState();
}

class _ImportPageState extends State<ImportPage> {
  final _text = TextEditingController();
  List<CalendarEvent> _events = const [];

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _parse() => setState(
    () => _events = fromIcs(
      _text.text,
      calendarId: widget.calendarId,
      newId: newId,
    ),
  );

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted || data?.text == null) return;
    _text.text = data!.text!;
    _parse();
  }

  static String _count(List<CalendarEvent> events) =>
      events.length == 1 ? '1 event' : '${events.length} events';

  Future<void> _import() async {
    final cubit = context.read<CollectionCubit<CalendarEvent>>();
    final events = _events;
    context
      ..pop<void>()
      ..toast('${_count(events)} imported');
    for (final event in events) {
      if (!await cubit.add(event)) return;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Import events'),
      actions: [
        TextButton(onPressed: _paste, child: const Text('Paste')),
        const SizedBox(width: 8),
      ],
    ),
    bottomNavigationBar: SafeArea(
      minimum: const EdgeInsets.all(16),
      child: FilledButton(
        onPressed: _events.isEmpty ? null : _import,
        child: Text(
          _events.isEmpty ? 'Nothing to import' : 'Import ${_count(_events)}',
        ),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Text(
          'Paste the contents of an .ics file. Repeats and skipped days are '
          'kept.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const ValueKey('ics_text'),
          controller: _text,
          minLines: 6,
          maxLines: 10,
          autocorrect: false,
          onChanged: (_) => _parse(),
          style: context.text.bodySmall,
          decoration: const InputDecoration(hintText: 'BEGIN:VCALENDAR'),
        ),
        if (_text.text.trim().isNotEmpty && _events.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              'No events found in this text',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
        if (_events.isNotEmpty) ...[
          const SectionHeader('Preview'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, e) in _events.indexed) ...[
                  if (i > 0) const Divider(indent: 16),
                  ListTile(
                    title: Text(e.title),
                    subtitle: Text(
                      [
                        Fmt.weekday(e.start),
                        context.span(e),
                        if (e.recurrence.repeats)
                          e.recurrence.describe(e.start),
                      ].join(' · '),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
