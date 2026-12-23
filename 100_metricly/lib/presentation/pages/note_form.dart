import 'package:metricly/core/core.dart';

import '../../domain/library.dart';
import '../board.dart';

/// Adds or edits a dated note that is marked on every chart.
class NoteForm extends StatefulWidget {
  const NoteForm({super.key, this.note});

  final Annotation? note;

  @override
  State<NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends State<NoteForm> {
  final _form = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.note?.text);
  late DateTime _date = widget.note?.date ?? Board.read(context).lastDay;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final board = Board.read(context);
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: board.firstDay,
      lastDate: DateTime.now(),
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final text = _text.text.trim();
    context
      ..store<Annotation>(
        Annotation(
          id: widget.note?.id ?? newId(),
          date: _date,
          text: text,
          author: widget.note?.author ?? Board.read(context).myName,
        ),
        isNew: widget.note == null,
        log: '${widget.note == null ? 'added' : 'edited'} the note "$text"',
      )
      ..pop<void>()
      ..toast('Note saved');
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text(
          widget.note == null ? 'What happened?' : 'Edit note',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _text,
          autofocus: true,
          maxLength: 60,
          validator: Validators.required,
          decoration: const InputDecoration(
            labelText: 'Note',
            hintText: 'Newsletter sent to 12,000 people',
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.event_outlined),
            title: Text(Fmt.date(_date)),
            trailing: const Text('Change'),
            onTap: _pick,
          ),
        ),
        FilledButton(onPressed: _save, child: const Text('Save note')),
      ],
    ),
  );
}
