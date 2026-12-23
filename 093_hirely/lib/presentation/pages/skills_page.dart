import 'package:hirely/core/core.dart';

import '../../domain/job.dart';
import '../../domain/profile.dart';
import '../cubits/career_desk.dart';
import '../widgets/blocks.dart';

/// Adds and removes skills. Suggests what employers ask for most.
class SkillsPage extends StatefulWidget {
  const SkillsPage({super.key, this.suggestions = const []});

  /// Shown first, for example the gaps of one job.
  final List<String> suggestions;

  @override
  State<SkillsPage> createState() => _SkillsPageState();
}

class _SkillsPageState extends State<SkillsPage> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _add(String skill) {
    final name = skill.trim();
    final profile =
        context.read<CollectionCubit<Profile>>().items.firstOrNull ??
        const Profile(id: 'me');
    final exists = profile.skills.any(
      (s) => s.toLowerCase() == name.toLowerCase(),
    );
    if (name.isEmpty || exists) return;
    CareerDesk.of(
      context,
    ).saveProfile(profile.copyWith(skills: [...profile.skills, name]));
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.profile;
    final own = {for (final s in profile.skills) s.toLowerCase()};
    final demand = <String, int>{};
    for (final job in context.watch<CollectionCubit<Job>>().items) {
      for (final s in job.skills) {
        demand[s] = (demand[s] ?? 0) + 1;
      }
    }
    final suggested = {
      ...widget.suggestions,
      ...(demand.keys.toList()
            ..sort((a, b) => demand[b]!.compareTo(demand[a]!)))
          .take(14),
    }.where((s) => !own.contains(s.toLowerCase()));
    return Scaffold(
      appBar: AppBar(title: const Text('Skills')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          TextField(
            controller: _text,
            textInputAction: TextInputAction.done,
            onSubmitted: _add,
            decoration: InputDecoration(
              hintText: 'Add a skill',
              suffixIcon: IconButton(
                tooltip: 'Add skill',
                onPressed: () => _add(_text.text),
                icon: const Icon(Icons.add_rounded),
              ),
            ),
          ),
          SectionHeader('Yours (${profile.skills.length})'),
          if (profile.skills.isEmpty)
            const Muted('Skills count for 60% of every match score.'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final s in profile.skills)
                InputChip(
                  label: Text(s),
                  deleteButtonTooltipMessage: 'Remove $s',
                  onDeleted: () => CareerDesk.of(context).saveProfile(
                    profile.copyWith(
                      skills: profile.skills.where((k) => k != s).toList(),
                    ),
                  ),
                ),
            ],
          ),
          const SectionHeader('In demand right now'),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final s in suggested)
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 16),
                  label: Text('$s (${demand[s] ?? 0})'),
                  onPressed: () => _add(s),
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Muted('Numbers show how many listed jobs ask for the skill.'),
        ],
      ),
    );
  }
}
