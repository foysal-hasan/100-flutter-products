import 'package:hirely/core/core.dart';

import '../../domain/profile.dart';
import '../cubits/career_desk.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key, this.experience});

  final Experience? experience;

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _form = GlobalKey<FormState>();
  late final _old = widget.experience;
  late final _title = TextEditingController(text: _old?.title);
  late final _company = TextEditingController(text: _old?.company);
  late final _summary = TextEditingController(text: _old?.summary);
  late var _start = _old?.start ?? DateTime(DateTime.now().year - 1);
  late var _end = _old?.end;

  @override
  void dispose() {
    _title.dispose();
    _company.dispose();
    _summary.dispose();
    super.dispose();
  }

  bool get _isBackwards => _end != null && _end!.isBefore(_start);

  Profile get _profile =>
      context.read<CollectionCubit<Profile>>().items.firstOrNull ??
      const Profile(id: 'me');

  void _store(List<Experience> items) => CareerDesk.of(context).saveProfile(
    _profile.copyWith(
      experience: items..sort((a, b) => b.start.compareTo(a.start)),
    ),
  );

  void _save() {
    if (!_form.currentState!.validate()) return;
    final entry = Experience(
      id: _old?.id ?? newId(),
      title: _title.text.trim(),
      company: _company.text.trim(),
      start: _start,
      end: _end,
      summary: _summary.text.trim(),
    );
    _store([
      for (final e in _profile.experience)
        if (e.id != entry.id) e,
      entry,
    ]);
    context.pop<void>();
  }

  void _delete() {
    final before = _profile;
    final desk = CareerDesk.of(context);
    _store([
      for (final e in before.experience)
        if (e.id != _old!.id) e,
    ]);
    context
      ..undoToast('Experience removed', () => desk.saveProfile(before))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: _old == null ? 'Add experience' : 'Edit experience',
    formKey: _form,
    submitLabel: 'Save experience',
    onSubmit: _isBackwards ? null : _save,
    actions: [
      if (_old != null)
        IconButton(
          tooltip: 'Delete experience',
          onPressed: _delete,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
    ],
    children: [
      TextFormField(
        controller: _title,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Job title'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _company,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'Company'),
        validator: Validators.required,
      ),
      DateField(
        label: 'Started',
        value: _start,
        yearsBack: 50,
        onChanged: (d) => setState(() => _start = d),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('I still work here'),
        value: _end == null,
        onChanged: (v) => setState(() => _end = v ? null : DateTime.now()),
      ),
      if (_end != null)
        DateField(
          label: 'Ended',
          value: _end!,
          yearsBack: 50,
          onChanged: (d) => setState(() => _end = d),
        ),
      if (_isBackwards)
        Callout(
          'The end date is before the start date.',
          icon: Icons.error_outline_rounded,
          color: context.colors.error,
        ),
      TextFormField(
        controller: _summary,
        minLines: 3,
        maxLines: 6,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'What did you achieve?'),
      ),
    ],
  );
}
