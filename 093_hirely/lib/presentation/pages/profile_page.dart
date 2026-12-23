import 'package:hirely/core/core.dart';

import '../../domain/document.dart';
import '../../domain/profile.dart';
import '../cubits/career_desk.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import 'documents_page.dart';
import 'experience_form_page.dart';
import 'hirely_settings_page.dart';
import 'profile_form_page.dart';
import 'skills_page.dart';
import '../widgets/tone_pill.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  void _open(BuildContext context, ProfileStep step) =>
      context.push<void>(switch (step) {
        ProfileStep.skills => const SkillsPage(),
        ProfileStep.experience => const ExperienceFormPage(),
        _ => const ProfileFormPage(),
      });

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit profile',
            onPressed: () => context.push<void>(const ProfileFormPage()),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const HirelySettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CollectionView<Profile>(
        builder: (context, _) {
          final profile = context.profile;
          final strength = profileStrength(profile);
          final missing = ProfileStep.values.where((s) => !s.isDone(profile));
          final documents = context.watch<CollectionCubit<Document>>().items;
          final symbol = context
              .watch<PreferencesCubit>()
              .state
              .currency
              .symbol;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            children: [
              Row(
                spacing: 16,
                children: [
                  ProgressRing(
                    value: strength / 100,
                    size: 84,
                    thickness: 6,
                    child: Avatar(user?.name ?? '', size: 64),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? '',
                          style: context.text.headlineSmall,
                        ),
                        Muted(
                          profile.headline.isEmpty
                              ? 'Add a headline'
                              : profile.headline,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (missing.isNotEmpty) ...[
                SectionHeader('Profile strength $strength%'),
                RowGroup(
                  children: [
                    for (final step in missing)
                      InfoTile(
                        leading: const IconTile(Icons.add_task_rounded),
                        title: step.label,
                        subtitle: '+${step.weight}%',
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _open(context, step),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 18),
              RowGroup(
                children: [
                  DetailRow(
                    'Location',
                    profile.location.isEmpty ? 'Not set' : profile.location,
                  ),
                  DetailRow('Remote work', profile.openToRemote ? 'Yes' : 'No'),
                  DetailRow(
                    'Salary goal',
                    profile.desiredSalary == 0
                        ? 'Not set'
                        : '$symbol${profile.desiredSalary}k a year',
                  ),
                  DetailRow(
                    'Experience',
                    '${profile.yearsOfExperience(DateTime.now()).toStringAsFixed(1)} years',
                  ),
                  if (profile.education.isNotEmpty)
                    InfoTile(title: 'Education', subtitle: profile.education),
                ],
              ),
              if (profile.about.isNotEmpty) ...[
                const SectionHeader('About'),
                Text(profile.about, style: context.text.bodyLarge),
              ],
              SectionHeader(
                'Skills',
                actionLabel: 'Edit',
                onAction: () => context.push<void>(const SkillsPage()),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final s in profile.skills) TonePill(s)],
              ),
              SectionHeader(
                'Work experience',
                actionLabel: 'Add',
                onAction: () => context.push<void>(const ExperienceFormPage()),
              ),
              if (profile.experience.isEmpty)
                const AppCard(child: Text('Nothing added yet.'))
              else
                RowGroup(
                  children: [
                    for (final e in profile.experience) _ExperienceTile(e),
                  ],
                ),
              const SectionHeader('Documents'),
              RowGroup(
                children: [
                  InfoTile(
                    leading: const IconTile(Icons.folder_open_rounded),
                    title: 'CVs and cover letters',
                    subtitle: plural(documents.length, 'document'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push<void>(const DocumentsPage()),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ExperienceTile extends StatelessWidget {
  const _ExperienceTile(this.experience);

  final Experience experience;

  @override
  Widget build(BuildContext context) => InfoTile(
    title: '${experience.title}, ${experience.company}',
    subtitle:
        '${Fmt.pattern('MMM y', experience.start)} to ${experience.end == null ? 'today' : Fmt.pattern('MMM y', experience.end!)}\n${experience.summary}',
    trailing: const Icon(Icons.edit_outlined, size: 18),
    onTap: () => context.push<void>(ExperienceFormPage(experience: experience)),
  );
}
