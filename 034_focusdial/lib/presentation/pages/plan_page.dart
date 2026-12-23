import 'package:focusdial/core/core.dart';

import '../../domain/focus.dart';
import '../../domain/plan.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/block_form.dart';
import '../widgets/plan_timeline.dart';
import '../widgets/visuals.dart';

class PlanPage extends StatefulWidget {
  const PlanPage({super.key});

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  /// Days from today.
  int _offset = 0;

  DateTime _day(int offset) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + offset);
  }

  int get _nowMinute {
    final now = DateTime.now();
    return now.hour * 60 + now.minute;
  }

  Future<void> _carryOver(List<PlanBlock> leftovers) async {
    final cubit = context.read<CollectionCubit<PlanBlock>>();
    final today = _day(0);
    final moved = carryOver(
      leftovers,
      blocksOn(cubit.items, today),
      today,
      _nowMinute < 8 * 60 ? 8 * 60 : _nowMinute,
    );
    if (moved.isEmpty) return context.toast('No free time left today');
    context.undoToast(
      '${moved.length} ${moved.length == 1 ? 'block' : 'blocks'} moved to today',
      () async {
        for (final block in leftovers) {
          await cubit.update(block);
        }
      },
    );
    for (final block in moved) {
      await cubit.update(block);
    }
  }

  @override
  Widget build(BuildContext context) {
    final day = _day(_offset);
    final sessions = context.watch<CollectionCubit<FocusSession>>().state.items;
    return Scaffold(
      appBar: AppBar(title: const Text('Plan')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_block',
        onPressed: () => context.sheet<void>((_) => BlockForm(day: day)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Book time'),
      ),
      body: CollectionView<PlanBlock>(
        builder: (context, all) {
          final blocks = blocksOn(all, day);
          final done = roundsDone(all, sessions);
          final leftovers = [
            for (final b in blocksOn(all, _day(-1)))
              if (done[b.id]! < b.rounds) b,
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
            children: [
              _DayStrip(
                offset: _offset,
                dayOf: _day,
                hasPlan: (day) => blocksOn(all, day).isNotEmpty,
                onSelect: (offset) => setState(() => _offset = offset),
              ),
              const SizedBox(height: Gap.lg),
              if (_offset == 0 && leftovers.isNotEmpty) ...[
                _Leftovers(
                  count: leftovers.length,
                  onMove: () => _carryOver(leftovers),
                ),
                const SizedBox(height: Gap.lg),
              ],
              if (blocks.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: Gap.xxl),
                  child: EmptyState(
                    icon: Icons.event_available_rounded,
                    title: 'Nothing booked',
                    message: _offset < 0
                        ? 'There was no plan for this day.'
                        : 'Give your most important task a time.',
                  ),
                )
              else ...[
                _Forecast(blocks: blocks, done: done),
                const SizedBox(height: Gap.lg),
                PlanTimeline(
                  blocks: blocks,
                  done: done,
                  nowMinute: _offset == 0 ? _nowMinute : null,
                  isPast: _offset < 0,
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DayStrip extends StatelessWidget {
  const _DayStrip({
    required this.offset,
    required this.dayOf,
    required this.hasPlan,
    required this.onSelect,
  });

  final int offset;
  final DateTime Function(int offset) dayOf;
  final bool Function(DateTime day) hasPlan;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      for (var i = -1; i <= 5; i++)
        Expanded(
          child: Semantics(
            button: true,
            selected: i == offset,
            label: Fmt.weekday(dayOf(i)),
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => onSelect(i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: i == offset ? context.colors.primary : null,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: i == 0 && i != offset
                        ? context.colors.primary
                        : context.colors.outlineVariant,
                  ),
                ),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    color: i == offset ? context.colors.onPrimary : null,
                  ),
                  child: Column(
                    children: [
                      Text(
                        Fmt.pattern('E', dayOf(i)),
                        style: const TextStyle(fontSize: 11),
                      ),
                      Text(
                        '${dayOf(i).day}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: !hasPlan(dayOf(i))
                              ? null
                              : i == offset
                              ? context.colors.onPrimary
                              : context.colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

class _Leftovers extends StatelessWidget {
  const _Leftovers({required this.count, required this.onMove});

  final int count;
  final VoidCallback onMove;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
    child: Row(
      children: [
        const Icon(Icons.redo_rounded, size: 20),
        const SizedBox(width: Gap.md),
        Expanded(
          child: Text(
            '$count unfinished from yesterday',
            style: context.text.bodyMedium,
          ),
        ),
        TextButton(onPressed: onMove, child: const Text('Move here')),
      ],
    ),
  );
}

/// What the day adds up to.
class _Forecast extends StatelessWidget {
  const _Forecast({required this.blocks, required this.done});

  final List<PlanBlock> blocks;
  final Map<String, int> done;

  @override
  Widget build(BuildContext context) {
    final goal = context.select((PrefsCubit c) => c.state.dailyGoal);
    final presets = context.watch<CollectionCubit<TimerPreset>>();
    final focus = blocks.fold<int>(
      0,
      (sum, b) =>
          sum +
          b.rounds * (presets.byId(b.presetId) ?? TimerPreset.classic).focus,
    );
    final rounds = blocks.fold<int>(0, (sum, b) => sum + b.rounds);
    final finished = blocks.fold<int>(0, (sum, b) => sum + done[b.id]!);
    return Row(
      children: [
        for (final (value, label) in [
          (
            formatMinutes(focus),
            focus >= goal ? 'covers your goal' : 'planned',
          ),
          ('$finished/$rounds', 'rounds done'),
          (formatClock(blocks.last.end), 'day ends'),
        ])
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: context.text.headlineSmall),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(color: context.muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
