import 'package:hirely/core/core.dart';

import '../../domain/application.dart';
import '../cubits/career_desk.dart';
import 'blocks.dart';

/// Timeline of status changes and private notes with a note field.
class ApplicationHistory extends StatefulWidget {
  const ApplicationHistory(this.application, {super.key});

  final Application application;

  @override
  State<ApplicationHistory> createState() => _ApplicationHistoryState();
}

class _ApplicationHistoryState extends State<ApplicationHistory> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _add() {
    if (_note.text.trim().isEmpty) return;
    CareerDesk.of(context).addNote(widget.application, _note.text);
    _note.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final events = widget.application.events.reversed.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _note,
          minLines: 1,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: 'Private note',
            suffixIcon: IconButton(
              tooltip: 'Save note',
              onPressed: _add,
              icon: Icon(Icons.send_rounded, color: context.colors.primary),
            ),
          ),
        ),
        const SizedBox(height: 18),
        for (final (i, event) in events.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 14,
              children: [
                Column(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.only(top: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: event.isNote
                            ? context.colors.tertiary
                            : context.colors.primary,
                      ),
                    ),
                    if (i < events.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: context.colors.outlineVariant,
                        ),
                      ),
                  ],
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.text,
                          style: event.isNote
                              ? context.text.bodyMedium
                              : context.text.titleSmall,
                        ),
                        Muted(
                          '${event.isNote ? 'Note, ' : ''}${Fmt.date(event.at)}',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
