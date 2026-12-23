import 'package:metricly/core/core.dart';

import '../../domain/library.dart';
import '../board.dart';

/// Names and describes a report. Creates one from [query] or edits [report].
class ReportForm extends StatefulWidget {
  const ReportForm({super.key, required this.query, this.report});

  final Query query;
  final SavedReport? report;

  @override
  State<ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<ReportForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.report?.name);
  late final _note = TextEditingController(text: widget.report?.note);
  late bool _pinned = widget.report?.pinned ?? false;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final name = _name.text.trim();
    final report = SavedReport(
      id: widget.report?.id ?? newId(),
      name: name,
      note: _note.text.trim(),
      pinned: _pinned,
      query: widget.query,
      owner: widget.report?.owner ?? Board.read(context).myName,
    );
    context
      ..store<SavedReport>(
        report,
        isNew: widget.report == null,
        log: '${widget.report == null ? 'saved' : 'edited'} the report "$name"',
      )
      ..pop<void>()
      ..toast('Report saved');
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text(
          widget.report == null ? 'Save report' : 'Report details',
          style: context.text.titleLarge,
        ),
        Text(widget.query.summary),
        TextFormField(
          controller: _name,
          maxLength: 40,
          validator: Validators.required,
          decoration: const InputDecoration(
            labelText: 'Report name',
            counterText: '',
          ),
        ),
        TextFormField(
          controller: _note,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'What should readers know? (optional)',
            alignLabelWithHint: true,
          ),
        ),
        Card(
          child: SwitchListTile(
            title: const Text('Pin to overview'),
            value: _pinned,
            onChanged: (v) => setState(() => _pinned = v),
          ),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    ),
  );
}
