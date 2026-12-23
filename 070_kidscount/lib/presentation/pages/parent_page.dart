import 'package:kidscount/core/core.dart';

import '../../domain/family.dart';
import '../../domain/level.dart';
import '../../domain/player.dart';
import '../../domain/session.dart';
import '../../domain/skill.dart';
import '../family_context.dart';
import '../widgets/buddy.dart';
import 'family_settings_page.dart';
import 'history_page.dart';
import 'player_form_page.dart';
import 'skill_page.dart';

/// Report for adults. Opens only through the gate and closes with it.
class ParentPage extends StatefulWidget {
  const ParentPage({super.key});

  @override
  State<ParentPage> createState() => _ParentPageState();
}

class _ParentPageState extends State<ParentPage> {
  String? _playerId;

  @override
  Widget build(BuildContext context) {
    final family = context.watchFamily();
    final player =
        family.players.where((p) => p.id == _playerId).firstOrNull ??
        family.player ??
        family.players.firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: const Text('For parents'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const FamilySettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: player == null
          ? const EmptyState(
              icon: Icons.child_care_rounded,
              title: 'No children yet',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: [
                if (family.players.length > 1) ...[
                  ChoiceChips<String>(
                    values: [for (final p in family.players) p.id],
                    selected: player.id,
                    labelOf: (id) =>
                        family.players.firstWhere((p) => p.id == id).name,
                    onSelected: (id) => setState(() => _playerId = id),
                  ),
                  const SizedBox(height: 16),
                ],
                _Report(family: family, player: player),
              ],
            ),
    );
  }
}

class _Report extends StatelessWidget {
  const _Report({required this.family, required this.player});

  final Family family;
  final Player player;

  static String _minutes(int seconds) =>
      seconds == 0 ? '0 min' : '${(seconds / 60).ceil()} min';

  @override
  Widget build(BuildContext context) {
    final games = family.gamesOf(player.id);
    final week = weekOfPlay(games, family.now);
    final done = bestStars(games).length;
    final weak = family.weakestSkill(player.id);
    final limit = family.settings.dailyMinutes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          onTap: () => context.push<void>(PlayerFormPage(player: player)),
          child: Row(
            children: [
              Buddy(player.animal, size: 64),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(player.name, style: context.text.headlineSmall),
                    Text(
                      '${player.age} years, $done of ${family.levels.length} levels',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.edit_outlined),
            ],
          ),
        ),
        const SectionHeader('Play time'),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_minutes(week.last)} today',
                style: context.text.headlineSmall,
              ),
              Text(
                limit == 0 ? 'No daily limit' : 'Limit of $limit minutes a day',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              BarChart(
                height: 120,
                color: Play.purple,
                highlight: 6,
                format: (v) => v == 0 ? '' : '${v.round()}',
                points: [
                  for (final (i, seconds) in week.indexed)
                    ChartPoint(
                      Fmt.pattern(
                        'E',
                        DateTime(
                          family.now.year,
                          family.now.month,
                          family.now.day - 6 + i,
                        ),
                      ),
                      seconds == 0 ? 0 : (seconds / 60).ceilToDouble(),
                    ),
                ],
              ),
            ],
          ),
        ),
        if (weak != null) ...[
          const SectionHeader('Try this at home'),
          AppCard(
            color: Color.alphaBlend(
              Play.star.withValues(alpha: 0.18),
              context.colors.surfaceContainerLow,
            ),
            onTap: () =>
                context.push<void>(SkillPage(playerId: player.id, skill: weak)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(skillIcon(weak), size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(weak.goal, style: context.text.titleMedium),
                      const SizedBox(height: 4),
                      Text(weak.tip, style: context.text.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SectionHeader('Skills'),
        Card(
          child: Column(
            children: [
              for (final (i, skill) in Skill.values.indexed) ...[
                if (i > 0) const Divider(indent: 64),
                _SkillRow(
                  skill: skill,
                  mastery: family.mastery(player.id, skill),
                  onTap: () => context.push<void>(
                    SkillPage(playerId: player.id, skill: skill),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () => context.push<void>(HistoryPage(playerId: player.id)),
          icon: const Icon(Icons.history_rounded),
          label: Text('All ${games.length} games'),
        ),
      ],
    );
  }
}

class _SkillRow extends StatelessWidget {
  const _SkillRow({
    required this.skill,
    required this.mastery,
    required this.onTap,
  });

  final Skill skill;
  final Mastery mastery;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final started = mastery != Mastery.untouched;
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: skillColor(skill),
        child: Icon(skillIcon(skill), color: Colors.white, size: 22),
      ),
      title: Text(skill.goal),
      subtitle: Text(mastery.label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 3,
        children: [
          for (var i = 1; i < Mastery.values.length; i++)
            Container(
              width: 10,
              height: 18,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: started && mastery.index >= i
                    ? skillColor(skill)
                    : context.colors.onSurface.withValues(alpha: 0.12),
              ),
            ),
        ],
      ),
    );
  }
}
