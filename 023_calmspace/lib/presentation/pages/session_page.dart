import 'package:calmspace/core/core.dart';

import '../../domain/meditation.dart';
import '../../domain/practice_plan.dart';
import '../../domain/wellbeing.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/mood_style.dart';
import '../widgets/scene_art.dart';
import '../widgets/session_card.dart';
import 'guide_page.dart';
import 'player_page.dart';

/// What to expect from a session, and how it went before.
class SessionPage extends StatefulWidget {
  const SessionPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  State<SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<SessionPage> {
  int? _before;

  @override
  Widget build(BuildContext context) {
    final sessions = context.watch<CollectionCubit<Meditation>>();
    final session = sessions.byId(widget.sessionId);
    if (session == null) return Scaffold(appBar: AppBar());
    final past = context
        .watchSittings()
        .where((s) => s.meditationId == session.id)
        .toList();
    final lift = whatHelps(past, minimum: 1).firstOrNull;
    final guide = context
        .watch<CollectionCubit<Guide>>()
        .items
        .where((g) => g.name == session.guide)
        .firstOrNull;
    final related = [
      for (final m in sessions.items)
        if (m.topic == session.topic && m.id != session.id) m,
    ].take(3);
    return Scaffold(
      appBar: AppBar(actions: [FavoriteButton(session)]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          SizedBox(
            height: 210,
            child: SceneArt(
              color: Color(session.color),
              seed: session.title.length,
              night: session.topic == Topic.sleep,
              radius: 30,
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(session.title, style: context.text.headlineMedium),
          const SizedBox(height: Gap.sm),
          Text(
            '${session.minutes} min · ${session.topic.label}',
            style: context.text.titleSmall?.copyWith(
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(session.summary, style: context.text.bodyLarge),
          const SizedBox(height: Gap.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How do you feel before you start?',
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 14),
                LevelPicker(
                  value: _before,
                  onChanged: (level) =>
                      setState(() => _before = level == _before ? null : level),
                ),
              ],
            ),
          ),
          const SectionHeader('What you will do'),
          for (final (i, step) in session.steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 56,
                    child: Text(
                      Fmt.clock(
                        Duration(
                          seconds:
                              session.minutes * 60 * i ~/ session.steps.length,
                        ),
                      ),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(child: Text(step, style: context.text.bodyLarge)),
                ],
              ),
            ),
          if (past.isNotEmpty) ...[
            const SectionHeader('You and this session'),
            Text(
              'Practised ${past.length == 1 ? 'once' : '${past.length} times'}, '
              'last on ${Fmt.dayMonth(past.first.date)}.'
              '${lift != null && lift.average > 0 ? ' It usually leaves you lighter.' : ''}',
              style: context.text.bodyLarge,
            ),
          ],
          if (guide != null) ...[
            const SectionHeader('Your guide'),
            AppCard(
              onTap: () => context.push<void>(GuidePage(guide: guide)),
              child: Row(
                children: [
                  Avatar(guide.name, color: Color(guide.color)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(guide.name, style: context.text.titleMedium),
                        Text(
                          guide.style,
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
          SectionHeader('More on ${session.topic.label.toLowerCase()}'),
          for (final m in related) SessionRow(m),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: () => context.push<void>(
            PlayerPage(plan: PracticePlan.session(session), before: _before),
          ),
          child: const Text('Begin'),
        ),
      ),
    );
  }
}
