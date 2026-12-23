import 'package:lingoleap/core/core.dart';

import '../../domain/lesson.dart';
import '../../domain/rewards.dart';
import '../cubits/prefs_cubit.dart';
import '../study_context.dart';
import '../widgets/counters.dart';
import '../widgets/palette.dart';
import '../widgets/path_node.dart';
import '../widgets/quest_tile.dart';
import 'guide_page.dart';

class PathPage extends StatelessWidget {
  const PathPage({super.key});

  @override
  Widget build(BuildContext context) {
    final learner = context.watchLearner;
    final path = context.watchPath;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Spanish'),
        actions: const [ThemeToggleButton(), InboxButton()],
      ),
      body: Column(
        children: [
          if (learner != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Column(
                spacing: 10,
                children: [
                  CounterBar(learner: learner),
                  const _TodayCard(),
                ],
              ),
            ),
          Expanded(
            child: CollectionView<CourseUnit>(
              builder: (context, units) =>
                  learner == null || path.lessons.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _CourseMap(
                      key: ValueKey(path.current?.id),
                      units: units,
                      path: path,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// All units, scrolled to the current lesson when first shown.
class _CourseMap extends StatefulWidget {
  const _CourseMap({super.key, required this.units, required this.path});

  final List<CourseUnit> units;
  final CoursePath path;

  @override
  State<_CourseMap> createState() => _CourseMapState();
}

class _CourseMapState extends State<_CourseMap> {
  final _current = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _current.currentContext;
      if (target != null) Scrollable.ensureVisible(target, alignment: 0.55);
    });
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final unit in widget.units) ...[
          _UnitBanner(
            unit: unit,
            done: widget.path.doneIn(unit.id),
            total: widget.path.inUnit(unit.id).length,
            isOpen: widget.path.isUnitOpen(unit.id),
          ),
          for (final lesson in widget.path.inUnit(unit.id))
            PathNode(
              key: lesson.id == widget.path.current?.id ? _current : null,
              lesson: lesson,
              status: widget.path.statusOf(lesson),
              color: unitColor(unit.number),
              index: widget.path.lessons.indexOf(lesson),
            ),
          CheckpointNode(unit: unit, isDone: widget.path.isUnitDone(unit.id)),
        ],
      ],
    ),
  );
}

/// Daily goal and the next open quest.
class _TodayCard extends StatelessWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context) {
    final goal = context.watch<PrefsCubit>().state.dailyGoal;
    final xp = context.watchLearner?.xpOn(DateTime.now()) ?? 0;
    final quests = context.watchQuests;
    final done = quests.where((q) => q.isComplete).length;
    return AppCard(
      onTap: () => context.sheet<void>((_) => const _QuestSheet()),
      child: Row(
        children: [
          ProgressRing(
            value: xp / goal,
            size: 56,
            thickness: 7,
            child: Icon(
              xp >= goal ? Icons.check_rounded : Icons.bolt_rounded,
              color: context.colors.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  xp >= goal ? 'Daily goal reached' : '$xp of $goal XP today',
                  style: context.text.titleMedium,
                ),
                Text(
                  '$done of ${quests.length} daily quests done',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.expand_more_rounded),
        ],
      ),
    );
  }
}

class _QuestSheet extends StatelessWidget {
  const _QuestSheet();

  @override
  Widget build(BuildContext context) {
    final List<Quest> quests = context.watchQuests;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Daily quests', style: context.text.titleLarge),
        const SizedBox(height: 4),
        Text(
          'New quests every day at midnight.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        for (final quest in quests) QuestTile(quest: quest),
      ],
    );
  }
}

class _UnitBanner extends StatelessWidget {
  const _UnitBanner({
    required this.unit,
    required this.done,
    required this.total,
    required this.isOpen,
  });

  final CourseUnit unit;
  final int done;
  final int total;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final color = unitColor(unit.number);
    final ink = inkOn(color);
    return Container(
      margin: const EdgeInsets.only(top: 14, bottom: 10),
      padding: const EdgeInsets.fromLTRB(18, 16, 10, 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'UNIT ${unit.number}  ·  $done/$total',
                  style: context.text.labelMedium?.copyWith(
                    color: ink.withValues(alpha: 0.82),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  unit.title,
                  style: context.text.titleLarge?.copyWith(color: ink),
                ),
                Text(
                  unit.goal,
                  style: context.text.bodyMedium?.copyWith(color: ink),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            tooltip: 'Guide for unit ${unit.number}',
            onPressed: () => context.push<void>(GuidePage(unit: unit)),
            style: IconButton.styleFrom(
              side: BorderSide(color: ink.withValues(alpha: 0.4), width: 1.5),
            ),
            icon: Icon(
              isOpen ? Icons.menu_book_rounded : Icons.menu_book_outlined,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}
