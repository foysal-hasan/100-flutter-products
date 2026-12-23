import 'package:codekata/core/core.dart';

import '../../domain/challenge.dart';
import '../../domain/dojo.dart';
import '../dojo_context.dart';
import '../widgets/code_block.dart';
import 'challenge_page.dart';
import 'dojo_settings_page.dart';
import 'quiz_page.dart';
import 'sprint_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final dojo = context.watchDojo();
    final settings = context.settings;
    final due = dojo.dueKatas;
    final pool = dojo.katas.where((k) => settings.uses(k.track)).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '~/codekata',
          style: CodeTheme.style(18).copyWith(
            color: context.colors.onSurface,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const DojoSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: CollectionView<Challenge>(
        empty: const EmptyState(
          icon: Icons.terminal_rounded,
          title: 'No challenges',
        ),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          children: [
            _RankCard(dojo: dojo),
            const SizedBox(height: 12),
            if (dojo.daily case final daily?) _DailyCard(dojo, daily),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.replay_rounded,
              title: due.isEmpty
                  ? 'Nothing to repeat'
                  : '${due.length} to repeat',
              body: due.isEmpty
                  ? 'Questions return at growing intervals.'
                  : 'Before you forget: ${{for (final k in due) k.topic}.take(3).join(', ')}',
              onTap: due.isEmpty
                  ? null
                  : () => context.push<void>(
                      QuizPage(title: 'Review', katas: due.take(10).toList()),
                    ),
            ),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.shuffle_rounded,
              title: 'Mixed round',
              body: 'Five questions, new and weak ones first',
              onTap: pool.isEmpty
                  ? null
                  : () => context.push<void>(
                      QuizPage(title: 'Mixed round', katas: dojo.round(pool)),
                    ),
            ),
            const SizedBox(height: 12),
            _ActionCard(
              icon: Icons.bolt_rounded,
              title: 'Sprint',
              body: _best(dojo) == 0
                  ? '${settings.sprintSeconds} seconds, as many as you can'
                  : '${settings.sprintSeconds} seconds. Your best is ${_best(dojo)}',
              onTap: pool.isEmpty
                  ? null
                  : () => context.push<void>(
                      SprintPage(katas: pool, track: 'All tracks'),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static int _best(Dojo dojo) =>
      dojo.sprints.fold(0, (b, s) => s.correct > b ? s.correct : b);
}

class _RankCard extends StatelessWidget {
  const _RankCard({required this.dojo});

  final Dojo dojo;

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user);
    final rank = dojo.rank;
    final next = rank.next;
    final goal = context.settings.dailyGoal;
    final today = dojo.today;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.name ?? 'Your rank',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(rank.name, style: context.text.displaySmall),
                  ],
                ),
              ),
              ProgressRing(
                value: today.answers / goal,
                size: 66,
                thickness: 7,
                color: context.pass,
                child: Text(
                  '${today.answers}/$goal',
                  style: context.text.labelLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: next == null
                ? 1
                : (dojo.points - rank.from) / (next - rank.from),
            minHeight: 6,
            color: context.pass,
            backgroundColor: context.pass.withValues(alpha: 0.16),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  next == null
                      ? '${Fmt.number(dojo.points)} points, highest rank'
                      : '${Fmt.number(next - dojo.points)} points to the next rank',
                  style: context.text.bodySmall,
                ),
              ),
              Icon(
                Icons.local_fire_department_rounded,
                size: 16,
                color: dojo.streak > 0
                    ? const Color(0xFFF97316)
                    : context.colors.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text('${dojo.streak} days', style: context.text.labelLarge),
            ],
          ),
        ],
      ),
    );
  }
}

class _DailyCard extends StatelessWidget {
  const _DailyCard(this.dojo, this.challenge);

  final Dojo dojo;
  final Challenge challenge;

  @override
  Widget build(BuildContext context) {
    final solved = dojo.isSolved(challenge.id);
    return AppCard(
      padding: const EdgeInsets.all(18),
      onTap: () => context.push<void>(ChallengePage(challengeId: challenge.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Challenge of the day',
                  style: context.text.labelLarge?.copyWith(color: context.pass),
                ),
              ),
              Text(
                challenge.difficulty.label,
                style: context.text.labelLarge?.copyWith(
                  color: context.difficultyColor(challenge.difficulty),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(challenge.title, style: context.text.headlineSmall),
          const SizedBox(height: 4),
          Text(challenge.description, style: context.text.bodyMedium),
          const SizedBox(height: 14),
          CodeBlock(
            '${challenge.tests.first.call(challenge.functionName)}\n// ${challenge.tests.first.expectedText}',
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () =>
                  context.push<void>(ChallengePage(challengeId: challenge.id)),
              child: Text(solved ? 'Solved. Open again' : 'Write the function'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Row(
      children: [
        Icon(
          icon,
          color: onTap == null ? context.colors.onSurfaceVariant : context.pass,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.titleMedium),
              Text(
                body,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (onTap != null) const Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}
