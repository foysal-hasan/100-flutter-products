import 'package:hirely/core/core.dart';

import '../../domain/profile.dart';
import '../cubits/career_desk.dart';
import '../widgets/form_fields.dart';

class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key});

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _form = GlobalKey<FormState>();
  late final _profile =
      context.read<CollectionCubit<Profile>>().items.firstOrNull ??
      const Profile(id: 'me');
  late final _headline = TextEditingController(text: _profile.headline);
  late final _location = TextEditingController(text: _profile.location);
  late final _about = TextEditingController(text: _profile.about);
  late final _education = TextEditingController(text: _profile.education);
  late final _salary = TextEditingController(text: '${_profile.desiredSalary}');
  late var _remote = _profile.openToRemote;

  @override
  void dispose() {
    for (final c in [_headline, _location, _about, _education, _salary]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    CareerDesk.of(context).saveProfile(
      _profile.copyWith(
        headline: _headline.text.trim(),
        location: _location.text.trim(),
        about: _about.text.trim(),
        education: _education.text.trim(),
        desiredSalary: int.parse(_salary.text.trim()),
        openToRemote: _remote,
      ),
    );
    context
      ..pop<void>()
      ..toast('Profile saved. Match scores are updated.');
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: 'Edit profile',
    formKey: _form,
    submitLabel: 'Save profile',
    onSubmit: _save,
    children: [
      TextFormField(
        controller: _headline,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Headline'),
        validator: Validators.required,
      ),
      TextFormField(
        controller: _location,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(labelText: 'City'),
        validator: Validators.required,
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Open to remote work'),
        value: _remote,
        onChanged: (v) => setState(() => _remote = v),
      ),
      CountField(
        controller: _salary,
        label: 'Salary goal, thousands a year',
        max: 1000,
      ),
      TextFormField(
        controller: _about,
        minLines: 4,
        maxLines: 8,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'About you'),
      ),
      TextFormField(
        controller: _education,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Education'),
      ),
    ],
  );
}
