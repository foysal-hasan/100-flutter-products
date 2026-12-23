import 'package:meetcircle/core/core.dart';

import '../../domain/meetup.dart';
import '../../domain/member.dart';
import '../../domain/place.dart';
import '../widgets/lookups.dart';

class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key, required this.profile});

  final Member profile;

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  late final _bio = TextEditingController(text: widget.profile.bio);
  late var _area = widget.profile.area;
  late final _interests = {...widget.profile.interests};

  @override
  void dispose() {
    _bio.dispose();
    super.dispose();
  }

  void _save() {
    context.read<MembersCubit>().update(
      widget.profile.copyWith(
        bio: _bio.text.trim(),
        area: _area,
        interests: _interests.toList(),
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
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(onPressed: _save, child: const Text('Save')),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Avatar(context.nameOf(me), size: 56),
          title: Text(context.nameOf(me), style: context.text.titleLarge),
          subtitle: const Text('Change display name'),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {
            final user = context.read<AccountCubit>().state.user;
            if (user != null) context.push<void>(EditProfilePage(user: user));
          },
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _bio,
          maxLength: 120,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'About you',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<Area>(
          initialValue: _area,
          decoration: const InputDecoration(
            labelText: 'Home neighbourhood',
            helperText: 'Distances are measured from here',
          ),
          items: [
            for (final area in Area.values)
              DropdownMenuItem(value: area, child: Text(area.label)),
          ],
          onChanged: (v) => _area = v!,
        ),
        const SectionHeader('Interests'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in Category.values)
              FilterChip(
                label: Text(c.label),
                labelStyle: TextStyle(
                  color: _interests.contains(c)
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
                selected: _interests.contains(c),
                onSelected: (on) => setState(
                  () => on ? _interests.add(c) : _interests.remove(c),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}
