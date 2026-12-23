import 'package:amora/core/core.dart';

import '../../domain/own_profile.dart';
import '../../domain/profile.dart';
import '../widgets/lookups.dart';
import '../widgets/prompt_editor.dart';

class ProfileFormPage extends StatefulWidget {
  const ProfileFormPage({super.key});

  @override
  State<ProfileFormPage> createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  late final OwnProfile _source = context.readMe();
  late final _job = TextEditingController(text: _source.job);
  late final _home = TextEditingController(text: _source.home);
  late var _gender = _source.gender;
  late var _intention = _source.intention;
  late final _interests = [..._source.interests];
  late var _prompts = [..._source.prompts];

  @override
  void dispose() {
    _job.dispose();
    _home.dispose();
    super.dispose();
  }

  void _toggleInterest(String interest) {
    if (_interests.contains(interest)) {
      setState(() => _interests.remove(interest));
    } else if (_interests.length >= OwnProfile.maxInterests) {
      context.toast('Pick up to ${OwnProfile.maxInterests}');
    } else {
      setState(() => _interests.add(interest));
    }
  }

  Future<void> _editPrompt([int? index]) async {
    final current = index == null ? null : _prompts[index];
    final result = await context.sheet<PromptAnswer>(
      (_) => PromptEditor(
        current: current,
        taken: {
          for (final p in _prompts)
            if (p != current) p.question,
        },
      ),
    );
    if (result == null) return;
    setState(
      () => _prompts = [
        for (final (i, p) in _prompts.indexed) i == index ? result : p,
        if (index == null) result,
      ],
    );
  }

  void _save() {
    context.read<OwnCubit>().update(
      context.readMe().copyWith(
        job: _job.text.trim(),
        home: _home.text.trim(),
        gender: _gender,
        intention: _intention,
        interests: [..._interests],
        prompts: _prompts,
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
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      children: [
        const SectionHeader('Prompts', padding: EdgeInsets.only(bottom: 10)),
        for (final (i, prompt) in _prompts.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              onTap: () => _editPrompt(i),
              padding: const EdgeInsets.fromLTRB(16, 14, 6, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 3,
                      children: [
                        Text(
                          prompt.question,
                          style: context.text.labelMedium?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                        Text(prompt.text, style: context.text.bodyLarge),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove prompt',
                    onPressed: () => setState(
                      () => _prompts = [
                        for (final p in _prompts)
                          if (p != prompt) p,
                      ],
                    ),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
          ),
        if (_prompts.length < OwnProfile.maxPrompts)
          OutlinedButton.icon(
            onPressed: _editPrompt,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add a prompt'),
          ),
        const SectionHeader('Basics'),
        TextField(
          controller: _job,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'What you do'),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: _home,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Neighbourhood',
            helperText: 'Never your street',
          ),
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<Gender>(
          initialValue: _gender,
          decoration: const InputDecoration(labelText: 'I am a'),
          items: [
            for (final gender in Gender.values)
              DropdownMenuItem(value: gender, child: Text(gender.label)),
          ],
          onChanged: (v) => _gender = v!,
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<Intention>(
          initialValue: _intention,
          decoration: const InputDecoration(labelText: 'Looking for'),
          items: [
            for (final intention in Intention.values)
              DropdownMenuItem(value: intention, child: Text(intention.label)),
          ],
          onChanged: (v) => _intention = v!,
        ),
        SectionHeader(
          'Interests ${_interests.length}/${OwnProfile.maxInterests}',
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final interest in interestOptions)
              FilterChip(
                label: Text(interest),
                labelStyle: TextStyle(
                  color: _interests.contains(interest)
                      ? context.colors.onPrimary
                      : context.colors.onSurface,
                ),
                selected: _interests.contains(interest),
                onSelected: (_) => _toggleInterest(interest),
              ),
          ],
        ),
      ],
    ),
  );
}
