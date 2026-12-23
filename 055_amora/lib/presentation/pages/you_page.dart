import 'package:amora/core/core.dart';

import '../../domain/own_profile.dart';
import '../../domain/profile.dart';
import '../cubits/people_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/portrait_view.dart';
import 'amora_settings_page.dart';
import 'portrait_page.dart';
import 'profile_form_page.dart';
import 'profile_page.dart';
import 'quiz_page.dart';
import 'safety_tips_page.dart';

/// The user's own profile and what would make it better.
class YouPage extends StatelessWidget {
  const YouPage({super.key});

  @override
  Widget build(BuildContext context) {
    final me = context.watchMe();
    final name = context.select((AccountCubit c) => c.state.user?.name ?? '');
    final people = context.watch<PeopleCubit>().items;
    final preview = me.preview(name, DateTime.now());
    final matches = people.where((p) => p.isMatch).length;
    final sent = people.where((p) => p.decision == Decision.liked).length;
    final received = people.where((p) => p.likesYou).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('You'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const AmoraSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 112,
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(4),
                      child: PortraitAvatar(me.portrait, size: 104),
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: IconButton.filled(
                        tooltip: 'Change portrait',
                        iconSize: 18,
                        onPressed: () =>
                            context.push<void>(const PortraitPage()),
                        icon: const Icon(Icons.brush_rounded),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${preview.firstName}, ${preview.age}',
                      style: context.text.headlineSmall,
                    ),
                    if (me.job.isNotEmpty)
                      Text(me.job, style: context.text.bodyLarge),
                    const SizedBox(height: 4),
                    TextButton(
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      onPressed: () =>
                          context.push<void>(ProfilePage.preview(preview)),
                      child: const Text('See as others do'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _Completeness(me),
          const SizedBox(height: 12),
          Row(
            spacing: 10,
            children: [
              for (final (label, value) in [
                ('Sent', sent),
                ('Received', received),
                ('Matches', matches),
              ])
                Expanded(
                  child: StatTile(label: label, value: '$value'),
                ),
            ],
          ),
          SettingsSection(
            title: 'Your profile',
            children: [
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit profile and prompts'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push<void>(const ProfileFormPage()),
              ),
              ListTile(
                leading: const Icon(Icons.auto_awesome_outlined),
                title: const Text('Match quiz'),
                subtitle: Text('${me.quiz.length} answers'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push<void>(const QuizPage()),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.pause_circle_outline_rounded),
                title: const Text('Take a break'),
                subtitle: const Text('Hide from new people, keep matches'),
                value: me.isPaused,
                onChanged: (on) =>
                    context.read<OwnCubit>().update(me.copyWith(isPaused: on)),
              ),
            ],
          ),
          SettingsSection(
            title: 'Feel safe',
            children: [
              ListTile(
                leading: const Icon(Icons.shield_outlined),
                title: const Text('Safety centre'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push<void>(const SafetyTipsPage()),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Completeness extends StatelessWidget {
  const _Completeness(this.me);

  final OwnProfile me;

  @override
  Widget build(BuildContext context) {
    final missing = me.missing;
    return AppCard(
      onTap: missing.isEmpty
          ? null
          : () => context.push<void>(
              missing.first == 'Take the quiz'
                  ? const QuizPage()
                  : const ProfileFormPage(),
            ),
      child: Row(
        spacing: 16,
        children: [
          ProgressRing(
            size: 58,
            thickness: 7,
            value: me.completeness,
            child: Text(
              Fmt.percent(me.completeness),
              style: context.text.labelMedium,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  missing.isEmpty ? 'Your profile is complete' : missing.first,
                  style: context.text.titleMedium,
                ),
                Text(
                  missing.isEmpty
                      ? 'Change a prompt now and then to keep it fresh.'
                      : 'Fuller profiles start better conversations.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
