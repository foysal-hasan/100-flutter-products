import 'package:volunteerly/core/core.dart';

import '../../domain/commitment.dart';
import '../../domain/opportunity.dart';
import '../field_actions.dart';

/// Logs hours given outside the app, or changes such an entry.
class LogHoursPage extends StatefulWidget {
  const LogHoursPage({super.key, this.editing});

  final Commitment? editing;

  @override
  State<LogHoursPage> createState() => _LogHoursPageState();
}

class _LogHoursPageState extends State<LogHoursPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.editing?.title);
  late final _group = TextEditingController(text: widget.editing?.group);
  late final _note = TextEditingController(text: widget.editing?.note);
  late Cause _cause = widget.editing?.cause ?? Cause.nature;
  late double _hours = widget.editing?.hours ?? 2;
  late DateTime _date = widget.editing?.start ?? DateTime.now();

  @override
  void dispose() {
    _title.dispose();
    _group.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Commitment>>();
    final group = _group.text.trim().isEmpty ? 'Private' : _group.text.trim();
    if (widget.editing case final current?) {
      cubit.update(
        current.copyWith(
          title: _title.text.trim(),
          group: group,
          cause: _cause,
          hours: _hours,
          start: _date,
          note: _note.text.trim(),
        ),
      );
    } else {
      cubit.add(
        Commitment(
          id: newId(),
          title: _title.text.trim(),
          group: group,
          cause: _cause,
          start: _date,
          hours: _hours,
          status: CommitmentStatus.submitted,
          submittedAt: DateTime.now(),
          note: _note.text.trim(),
        ),
      );
    }
    context
      ..pop<void>()
      ..toast(widget.editing == null ? 'Hours logged' : 'Entry updated');
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.editing;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing == null ? 'Log hours' : 'Edit entry'),
        actions: [
          if (editing != null)
            IconButton(
              tooltip: 'Delete entry',
              onPressed: () => context
                ..deleteCommitment(editing)
                ..pop<void>(),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Center(
              child: Text(
                hoursText(_hours),
                style: context.text.displayLarge?.copyWith(height: 1.1),
              ),
            ),
            const Center(child: Text('hours')),
            Slider(
              value: _hours,
              min: 0.5,
              max: 12,
              divisions: 23,
              label: hoursText(_hours),
              onChanged: (v) => setState(() => _hours = v),
            ),
            const SizedBox(height: Gap.md),
            TextFormField(
              controller: _title,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'What did you do?'),
              validator: Validators.required,
            ),
            const SizedBox(height: Gap.sm),
            TextFormField(
              controller: _group,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'For whom? (optional)',
              ),
            ),
            const SizedBox(height: Gap.lg),
            ChoiceChips<Cause>(
              values: Cause.values,
              selected: _cause,
              labelOf: (c) => c.label,
              onSelected: (c) => setState(() => _cause = c),
            ),
            const SizedBox(height: Gap.lg),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event_rounded),
              label: Text(Fmt.date(_date)),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _note,
              minLines: 2,
              maxLines: 4,
              maxLength: 140,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: Gap.md),
            FilledButton(
              onPressed: _save,
              child: Text(editing == null ? 'Save hours' : 'Save changes'),
            ),
          ],
        ),
      ),
    );
  }
}
