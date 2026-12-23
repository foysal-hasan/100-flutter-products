import 'package:threadly/core/core.dart';

import '../../domain/writer.dart';
import '../widgets/lookups.dart';

class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key, required this.profile});

  final Writer profile;

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _form = GlobalKey<FormState>();
  late final _handle = TextEditingController(text: widget.profile.handle);
  late final _bio = TextEditingController(text: widget.profile.bio);
  late final _link = TextEditingController(text: widget.profile.link);

  @override
  void dispose() {
    _handle.dispose();
    _bio.dispose();
    _link.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<WritersCubit>().update(
      widget.profile.withProfile(
        handle: _handle.text.trim(),
        bio: _bio.text.trim(),
        link: _link.text.trim(),
      ),
    );
    context
      ..pop()
      ..toast('Profile updated');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Edit profile'),
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 38)),
          onPressed: _save,
          child: const Text('Save'),
        ),
        const SizedBox(width: 16),
      ],
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Avatar(context.nameOf(me), size: 56),
            title: Text(context.nameOf(me), style: context.text.titleLarge),
            subtitle: const Text('Change display name'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              final user = context.read<AccountCubit>().state.user;
              if (user != null) {
                context.push<void>(EditProfilePage(user: user));
              }
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _handle,
            autocorrect: false,
            validator: (v) =>
                validateHandle(v, context.read<WritersCubit>().items),
            decoration: const InputDecoration(
              labelText: 'Username',
              prefixText: '@',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bio,
            maxLength: 160,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Bio',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: _link,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: const InputDecoration(labelText: 'Website'),
          ),
        ],
      ),
    ),
  );
}
