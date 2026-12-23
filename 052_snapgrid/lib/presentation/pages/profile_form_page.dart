import 'package:snapgrid/core/core.dart';

import '../../domain/creator.dart';
import '../widgets/lookups.dart';

/// Public details of the signed-in user.
class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key, required this.profile});

  final Creator profile;

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _form = GlobalKey<FormState>();
  late final _handle = TextEditingController(text: widget.profile.handle);
  late final _bio = TextEditingController(text: widget.profile.bio);
  late final _home = TextEditingController(text: widget.profile.home);
  late var _isPrivate = widget.profile.isPrivate;

  @override
  void dispose() {
    _handle.dispose();
    _bio.dispose();
    _home.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<CreatorsCubit>().update(
      widget.profile.withProfile(
        handle: _handle.text.trim(),
        bio: _bio.text.trim(),
        home: _home.text.trim(),
        isPrivate: _isPrivate,
      ),
    );
    context
      ..pop()
      ..toast('Profile updated');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit profile')),
    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(onPressed: _save, child: const Text('Save')),
      ),
    ),
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: Avatar(context.nameOf(me), size: 96)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              final user = context.read<AccountCubit>().state.user;
              if (user != null) {
                context.push<void>(EditProfilePage(user: user));
              }
            },
            child: const Text('Change display name'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _handle,
            autocorrect: false,
            validator: (v) =>
                validateHandle(v, context.read<CreatorsCubit>().items),
            decoration: const InputDecoration(
              labelText: 'Username',
              prefixText: '@',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _bio,
            maxLength: 120,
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
            controller: _home,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Based in',
              counterText: '',
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Private account'),
            subtitle: const Text('New followers need your approval'),
            value: _isPrivate,
            onChanged: (on) => setState(() => _isPrivate = on),
          ),
        ],
      ),
    ),
  );
}
