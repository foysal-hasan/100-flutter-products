import 'package:medimate/core/core.dart';

import '../../domain/care.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/fields.dart';
import '../widgets/layout.dart';
import '../widgets/med_context.dart';
import 'contact_form_page.dart';

class VisitFormPage extends StatefulWidget {
  const VisitFormPage({super.key, this.visit, this.contactId});

  final Visit? visit;

  /// Preselected contact of a new visit.
  final String? contactId;

  @override
  State<VisitFormPage> createState() => _VisitFormPageState();
}

class _VisitFormPageState extends State<VisitFormPage> {
  final _form = GlobalKey<FormState>();
  late final _purpose = TextEditingController(text: widget.visit?.purpose);
  late final _notes = TextEditingController(text: widget.visit?.notes);
  late String? _contactId = widget.visit?.contactId ?? widget.contactId;
  late DateTime _at = widget.visit?.at ?? _nextMorning();

  static DateTime _nextMorning() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 7, 9);
  }

  @override
  void dispose() {
    _purpose.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final visit = Visit(
      id: widget.visit?.id ?? newId(),
      personId:
          widget.visit?.personId ?? context.read<PrefsCubit>().state.personId,
      contactId: _contactId!,
      at: _at,
      purpose: _purpose.text.trim(),
      notes: _notes.text.trim(),
    );
    final cubit = context.read<CollectionCubit<Visit>>();
    context.pop<void>();
    await (widget.visit == null ? cubit.add(visit) : cubit.update(visit));
  }

  @override
  Widget build(BuildContext context) {
    final contacts = context.contacts;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.visit == null ? 'New visit' : 'Visit'),
        actions: [
          if (widget.visit != null)
            IconButton(
              tooltip: 'Delete visit',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => context
                ..removeWithUndo<Visit>(widget.visit!, 'Visit deleted')
                ..pop<void>(),
            ),
        ],
      ),
      bottomNavigationBar: BottomAction(label: 'Save visit', onPressed: _save),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            TextFormField(
              controller: _purpose,
              validator: Validators.required,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Purpose'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              key: ValueKey(contacts.length),
              initialValue: contacts.any((c) => c.id == _contactId)
                  ? _contactId
                  : null,
              isExpanded: true,
              validator: (id) => id == null ? 'Choose a contact' : null,
              decoration: const InputDecoration(labelText: 'With'),
              items: [
                for (final contact in contacts)
                  DropdownMenuItem(
                    value: contact.id,
                    child: Text(contact.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (id) => setState(() => _contactId = id),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => context.push<void>(const ContactFormPage()),
                child: const Text('Add a contact'),
              ),
            ),
            const SizedBox(height: 6),
            DateTimeField(
              label: 'When',
              value: _at,
              onChanged: (at) => setState(() => _at = at),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notes,
              minLines: 5,
              maxLines: 12,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: _at.isAfter(DateTime.now())
                    ? 'Questions to ask'
                    : 'What was said',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
